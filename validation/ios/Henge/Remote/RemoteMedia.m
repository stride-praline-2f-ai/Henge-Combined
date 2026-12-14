#import "RemoteMedia.h"
#import <arpa/inet.h>
#import <Metal/Metal.h>
#import <VideoToolbox/VideoToolbox.h>
#import <AVFoundation/AVFoundation.h>
#import <stdatomic.h>
#import <os/lock.h>
#import <QuartzCore/QuartzCore.h>
#include "RemoteSound.h"

// One encoder per authenticated connection. Never reference a guest pointer
// from a completion. CVMetalTexture and its pixel buffer live through the GPU.
@interface HRBuffer : NSObject {
@public
    CVPixelBufferRef pixels;
    CVMetalTextureRef texture;
    dispatch_semaphore_t slots;
}
@end
@implementation HRBuffer
- (void)dealloc {
    if (texture) CFRelease(texture);
    if (pixels) CFRelease(pixels);
    if (slots) dispatch_semaphore_signal(slots);
}
@end

@interface HREncoder : NSObject {
@public
    int edge;
    _Atomic int fps;
    _Atomic bool stopped, redraw;
    double last;
    CVMetalTextureCacheRef cache;
    CVPixelBufferPoolRef pool;
    unsigned width, height;
    dispatch_semaphore_t slots;
    dispatch_queue_t worker;
    VTCompressionSessionRef codec;
    unsigned encodedW, encodedH;
    int64_t pts;
    void (^sink)(NSData *, void (^)(void));
}
- (void)encode:(HRBuffer *)frame;
@end

static os_unfair_lock encoderLock = OS_UNFAIR_LOCK_INIT;
static HREncoder *active;
static _Atomic bool enabled;
static HREncoder *currentEncoder(void) {
    if (!atomic_load(&enabled)) return nil;
    os_unfair_lock_lock(&encoderLock);
    HREncoder *result = active;
    os_unfair_lock_unlock(&encoderLock);
    return result;
}
void hr_end(void) {
    atomic_store(&enabled, false);
    hr_sound_enable(false);
    os_unfair_lock_lock(&encoderLock);
    HREncoder *old = active;
    active = nil;
    os_unfair_lock_unlock(&encoderLock);
    if (old) {
        atomic_store(&old->stopped, true);
        dispatch_async(old->worker, ^{
            if (old->codec) VTCompressionSessionInvalidate(old->codec);
        });
    }
}
void hr_begin(int edge, int fps, BOOL sound, void (^sink)(NSData *, void (^)(void))) {
    hr_end();
    HREncoder *e = [HREncoder new];
    e->edge = MIN(3840, MAX(edge, 640));
    e->fps = MIN(60, MAX(fps, 15));
    e->slots = dispatch_semaphore_create(2);
    e->sink = [sink copy];
    e->worker = dispatch_queue_create("idream.remote.hevc", DISPATCH_QUEUE_SERIAL);
    os_unfair_lock_lock(&encoderLock);
    active = e;
    os_unfair_lock_unlock(&encoderLock);
    hr_sound_enable(sound);
    atomic_store(&enabled, true);
}
void hr_rate(int fps) {
    HREncoder *e = currentEncoder();
    if (e) e->fps = MIN(60, MAX(fps, 15));
}
BOOL hr_needs_redraw(void) {
    HREncoder *e = currentEncoder();
    return e && atomic_exchange(&e->redraw, false);
}

// Called by the serial presenter. Render the same shaders to an independent
// IOSurface, including the cursor. The normal drawable remains framebuffer-only.
id<MTLTexture> hr_target(id<MTLCommandBuffer> cb, unsigned w, unsigned h) {
    HREncoder *e = currentEncoder();
    if (!e || !w || !h || !cb) return nil;
    double now = CACurrentMediaTime();
    if (now - e->last < 0.94 / e->fps || dispatch_semaphore_wait(e->slots, DISPATCH_TIME_NOW)) {
        e->redraw = true;
        return nil;
    }
    HRBuffer *frame = [HRBuffer new];
    frame->slots = e->slots;
    double ratio = MIN(1., (double)e->edge / MAX(w,h));
    unsigned W = MAX(2u, ((unsigned)(w * ratio)) & ~1u);
    unsigned H = MAX(2u, ((unsigned)(h * ratio)) & ~1u);
    if (!e->cache && CVMetalTextureCacheCreate(NULL, NULL, cb.device, NULL, &e->cache)) return nil;
    if (!e->pool || W != e->width || H != e->height) {
        if (e->pool) { CFRelease(e->pool); e->pool = NULL; }
        NSDictionary *attrs = @{(id)kCVPixelBufferWidthKey:@(W), (id)kCVPixelBufferHeightKey:@(H),
            (id)kCVPixelBufferPixelFormatTypeKey:@(kCVPixelFormatType_32BGRA),
            (id)kCVPixelBufferMetalCompatibilityKey:@YES, (id)kCVPixelBufferIOSurfacePropertiesKey:@{}};
        if (CVPixelBufferPoolCreate(NULL, NULL, (__bridge CFDictionaryRef)attrs, &e->pool)) return nil;
        e->width = W; e->height = H;
    }
    NSDictionary *limit = @{(id)kCVPixelBufferPoolAllocationThresholdKey:@4};
    if (CVPixelBufferPoolCreatePixelBufferWithAuxAttributes(NULL, e->pool, (__bridge CFDictionaryRef)limit, &frame->pixels)) {
        e->redraw = true;
        return nil;
    }
    NSDictionary *usage = @{(id)kCVMetalTextureUsage:@(MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead)};
    if (CVMetalTextureCacheCreateTextureFromImage(NULL, e->cache, frame->pixels, (__bridge CFDictionaryRef)usage,
                                                MTLPixelFormatBGRA8Unorm, W, H, 0, &frame->texture)) return nil;
    id<MTLTexture> target = CVMetalTextureGetTexture(frame->texture);
    if (!target) return nil;
    e->last = now;
    e->redraw = false;
    [cb addCompletedHandler:^(id<MTLCommandBuffer> done) {
        if (done.status == MTLCommandBufferStatusCompleted && !e->stopped)
            dispatch_async(e->worker, ^{ @autoreleasepool { [e encode:frame]; } });
    }];
    return target;
}

static NSData *hr_packet(CMSampleBufferRef sample) {
    CMBlockBufferRef bytes = CMSampleBufferGetDataBuffer(sample);
    if (!bytes) return nil;
    size_t size = CMBlockBufferGetDataLength(bytes);
    if (!size || size > 8 * 1024 * 1024) return nil;
    // Send format with every access unit so a receiver can reconfigure on resize.
    NSMutableData *out = [NSMutableData dataWithCapacity:size+256];
    CMFormatDescriptionRef fmt = CMSampleBufferGetFormatDescription(sample);
    for (size_t i = 0; i < 3; i++) {
        const uint8_t *p = NULL;
        size_t n = 0;
        int prefix = 0;
        if (CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(fmt,i,&p,&n,NULL,&prefix) || !n || n>65535 || prefix!=4) return nil;
        uint16_t be = htons((uint16_t)n);
        [out appendBytes:&be length:2];
        [out appendBytes:p length:n];
    }
    NSUInteger offset = out.length;
    out.length += size;
    if (CMBlockBufferCopyDataBytes(bytes, 0, size, (uint8_t *)out.mutableBytes + offset)) return nil;
    return out;
}

@implementation HREncoder
- (void)dealloc {
    if (codec) { VTCompressionSessionInvalidate(codec); CFRelease(codec); }
    if (pool) CFRelease(pool);
    if (cache) CFRelease(cache);
}
- (void)encode:(HRBuffer *)frame {
    if (stopped) return;
    unsigned W = (unsigned)CVPixelBufferGetWidth(frame->pixels), H = (unsigned)CVPixelBufferGetHeight(frame->pixels);
    if (!codec || encodedW != W || encodedH != H) {
        if (codec) { VTCompressionSessionInvalidate(codec); CFRelease(codec); codec = NULL; }
        NSDictionary *spec = @{(id)kVTVideoEncoderSpecification_RequireHardwareAcceleratedVideoEncoder:@YES};
        if (VTCompressionSessionCreate(NULL,W,H,kCMVideoCodecType_HEVC,(__bridge CFDictionaryRef)spec,
                                       NULL,NULL,NULL,NULL,&codec)) {
            sink(nil, ^{}); return;
        }
        encodedW = W; encodedH = H;
        VTSessionSetProperty(codec,kVTCompressionPropertyKey_RealTime,kCFBooleanTrue);
        VTSessionSetProperty(codec,kVTCompressionPropertyKey_AllowFrameReordering,kCFBooleanFalse);
        VTSessionSetProperty(codec,kVTCompressionPropertyKey_MaxKeyFrameIntervalDuration,(__bridge CFNumberRef)@2);
        NSNumber *bitrate = @(MIN(22000000u,MAX(2500000u,W*H*4u)));
        VTSessionSetProperty(codec,kVTCompressionPropertyKey_AverageBitRate,(__bridge CFNumberRef)bitrate);
        VTSessionSetProperty(codec,kVTCompressionPropertyKey_ExpectedFrameRate,(__bridge CFNumberRef)@(atomic_load(&fps)));
        VTCompressionSessionPrepareToEncodeFrames(codec);
    }
    int64_t now = (int64_t)(CACurrentMediaTime()*1000000);
    BOOL afterIdle = now-pts > 1500000;
    pts = MAX(now,pts+1);
    NSDictionary *options = afterIdle ? @{(id)kVTEncodeFrameOptionKey_ForceKeyFrame:@YES} : nil;
    __weak HREncoder *weak = self;
    OSStatus rc = VTCompressionSessionEncodeFrameWithOutputHandler(codec,frame->pixels,CMTimeMake(pts,1000000),
        kCMTimeInvalid,(__bridge CFDictionaryRef)options,NULL,^(OSStatus status, VTEncodeInfoFlags flags, CMSampleBufferRef sample) {
            HREncoder *strong = weak;
            if (!strong || strong->stopped) return;
            if (flags & kVTEncodeInfo_FrameDropped) { strong->redraw = true; return; }
            NSData *packet = status || !sample ? nil : hr_packet(sample);
            strong->sink(packet, ^{ (void)frame->pixels; });
        });
    if (rc) sink(nil, ^{});
}
@end

// A receiver only ever sees complete, authenticated packets. Validate the three
// HEVC parameter sets and every length-prefixed NAL before submitting to AVKit.
CMSampleBufferRef hr_sample(NSData *packet, CMVideoFormatDescriptionRef *format) {
    const uint8_t *p = packet.bytes, *sets[3];
    size_t lengths[3], n = packet.length;
    if (!format || n > 9 * 1024 * 1024) return NULL;
    for (int i=0; i<3; ++i) {
        if (n < 2) return NULL;
        size_t size = ((size_t)p[0]<<8) | p[1]; p+=2; n-=2;
        if (size < 2 || size > n || ((p[0] >> 1) & 63) != 32+i) return NULL;
        lengths[i]=size; sets[i]=p; p+=size; n-=size;
    }
    if (!n) return NULL;
    for (size_t i=0; i<n;) {
        if (n-i < 4) return NULL;
        uint32_t len; memcpy(&len,p+i,4); i+=4;
        len=ntohl(len);
        if (len<2 || len>n-i) return NULL;
        i+=len;
    }
    BOOL same = *format != NULL;
    for (size_t i=0; same && i<3; i++) {
        const uint8_t *old; size_t l;
        same = !CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(*format,i,&old,&l,NULL,NULL)
            && l==lengths[i] && memcmp(old,sets[i],l)==0;
    }
    if (!same) {
        CMVideoFormatDescriptionRef fresh = NULL;
        if (CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL,3,sets,lengths,4,NULL,&fresh)) return NULL;
        CMVideoDimensions d = CMVideoFormatDescriptionGetDimensions(fresh);
        if (d.width<2 || d.height<2 || d.width>3840 || d.height>3840) { CFRelease(fresh); return NULL; }
        if (*format) CFRelease(*format);
        *format = fresh;
    }
    CMBlockBufferRef block = NULL;
    if (CMBlockBufferCreateWithMemoryBlock(NULL,NULL,n,NULL,NULL,0,n,0,&block)) return NULL;
    CMSampleBufferRef sample = NULL;
    CMSampleTimingInfo timing = {kCMTimeInvalid, CMTimeMake((int64_t)(CACurrentMediaTime()*1000000),1000000), kCMTimeInvalid};
    if (!CMBlockBufferReplaceDataBytes(p,block,0,n))
        CMSampleBufferCreateReady(NULL,block,*format,1,1,&timing,1,&n,&sample);
    CFRelease(block);
    if (sample) {
        CFArrayRef list = CMSampleBufferGetSampleAttachmentsArray(sample,true);
        CFDictionarySetValue((CFMutableDictionaryRef)CFArrayGetValueAtIndex(list,0),kCMSampleAttachmentKey_DisplayImmediately,kCFBooleanTrue);
    }
    return sample;
}

HRAudioRing hr_ring;
NSData *hr_audio(void) {
    uint8_t data[HR_PCM+5];
    unsigned n=hr_sound_read(data);
    return n ? [NSData dataWithBytes:data length:n] : nil;
}

@implementation HRDecoder {
    CMVideoFormatDescriptionRef _format;
}
- (CMSampleBufferRef)decodePacket:(NSData *)packet {
    return hr_sample(packet,&_format);
}
- (void)dealloc { if (_format) CFRelease(_format); }
@end

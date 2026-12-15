/* Replace only guest memory access. Exercise the production mapper, object
   cache and both planes using real Mach aliases and Metal command buffers. */
#define hv_pvg_lite_complete web_complete
#define hv_pvg_lite_surface web_descriptor
#define hv_pvg_lite_phys web_phys
#define hv_pvg_lite_old_driver web_legacy
#define hv_pvg_lite_task_objects web_list
#define hv_pvg_lite_task_read web_read
#import "pvg_metal.m"
#include <assert.h>
#include <math.h>

enum { pitch = 256, side = 64, span = 16384, ramBytes = 48 * span };
static uint8_t *ram, desc[0x400], taskData[4096];

static unsigned completed;
void web_complete(HvPvgLite *p, uint32_t channel, uint32_t stamp) {
    (void)p;
    assert(channel == 12 && stamp == 34);
    completed++;
}

const uint8_t *web_descriptor(HvPvgLite *p, uint32_t mapping) {
    (void)p;
    return mapping == 1 || mapping == 2 ? desc : NULL;
}
void *web_phys(HvPvgLite *p, uint64_t pa, uint64_t length) {
    (void)p;
    return pa < ramBytes && length <= ramBytes - pa ? ram + pa : NULL;
}
int web_legacy(HvPvgLite *p) { (void)p; return 0; }
uint64_t web_list(HvPvgLite *p, uint32_t task) { (void)p; (void)task; return 128; }
int web_read(HvPvgLite *p, uint32_t task, uint64_t off, void *to, uint32_t length) {
    (void)p; (void)task;
    if (off >= sizeof taskData || length > sizeof taskData - off) return -1;
    memcpy(to, taskData + off, length);
    return 0;
}

static void record(unsigned ref, unsigned mapping, unsigned plane, BOOL short_record) {
    unsigned at = 512 + 128 * ref;
    uint32_t entry[] = {OBJ_MAPPED_TEXTURE, at, 0};
    memcpy(taskData + 128 + 12 * ref, entry, sizeof entry);
    uint32_t head[] = {mapping, 0, 0x39, short_record ? 32 : 56, ref};
    memcpy(taskData + at, head, sizeof head);
    uint8_t *d = taskData + at + sizeof head;
    d[0] = MTLTextureType2D;
    uint16_t fmt = plane ? MTLPixelFormatR8Unorm : MTLPixelFormatBGR10A2Unorm;
    memcpy(d + 1, &fmt, 2);
    d[7] = d[11] = side;
    d[15] = d[19] = d[21] = d[23] = 1;
    d[40] = plane;
}

/* One identical command stream against iDream and the combined renderer.
   4 requests a synchronized result. 6 additionally declares a write.
   Exercise both a paired XR clear and writers that only touch opacity. */
static void measure(unsigned tag, BOOL paired, unsigned flags, BOOL partial) {
    completed = 0;
    enum { width = 352, colorPitch = 1536, alphaPitch = 512, alphaOff = 34 * span, bytes = 45 * span };
    memset(ram, 0, ramBytes);
    memset(desc, 0, sizeof desc);
    memset(taskData, 0, sizeof taskData);
    uint64_t sizes[] = {bytes, width, width};
    uint32_t header[] = {5, 'b3a8'};
    memcpy(desc, header, sizeof header);
    memcpy(desc + 0x18, sizes, sizeof sizes);
    desc[0x3e] = 2;
    for (unsigned i = 0; i < 2; i++) {
        uint64_t row = i ? alphaPitch : colorPitch;
        uint64_t fields[] = {i ? alphaOff : 0, 0, row * width, width, width, row, i ? 1 : 4};
        memcpy(desc + 0x88 + 0x80 * i, fields, sizeof fields);
        for (unsigned m = 1; m <= 2; m++) {
            unsigned ref = i + 1 + 2 * (m - 1);
            record(ref, m, i, NO);
            uint8_t *d = taskData + 512 + 128 * ref + 20;
            uint16_t fmt = i ? MTLPixelFormatR8Unorm : 550;
            uint32_t dim = width;
            memcpy(d + 1, &fmt, 2);
            memcpy(d + 7, &dim, 4);
            memcpy(d + 11, &dim, 4);
        }
    }
    uint32_t *pages = (uint32_t *)(ram + span);
    for (unsigned k = 0; k < bytes / span; k++) pages[k] = 9 + k * 4;
    uint8_t *pixels = ram + 2 * span;
    memset(pixels, 0, bytes);
    HvReplay *r = [HvReplay new];
    r->device = MTLCreateSystemDefaultDevice();
    r->queue = [r->device newCommandQueue];
    r->surfaces = [NSMutableDictionary new];
    r->mapped_textures = [NSMutableDictionary new];
    r->planar = [NSMutableDictionary new];
    HvTaskObjectTable *objects = [r taskTable:1];
#ifdef REFERENCE
    r->planar_uses = [NSMutableDictionary new];
    r->planar_hashes = [NSMutableDictionary new];
#endif
    r->completions = dispatch_group_create();
    r->worker = dispatch_queue_create("sync", DISPATCH_QUEUE_SERIAL);
    unsigned expected = 0;
    uint32_t ref = paired ? 1 : 2;
    HvObject *target = [r object:ref task:1];
    assert(target && target->object && target->surface && target->surface->iosurface);
    uint32_t packet[0x248/4] = {0};
    uint32_t len = tag == 26 ? sizeof packet : 0x58;
    uint8_t *p = (uint8_t *)packet;
    if (tag == 26) {
        uint16_t actions[] = {MTLLoadActionClear, MTLStoreActionStore};
        double clear[] = {paired ? 1 : 0.5, 0, 0, 0.5};
        memcpy(p + 0x4c, &ref, 4);
        memcpy(p + 0x4c + 20, actions, sizeof actions);
        memcpy(p + 0x4c + 0x1c, clear, sizeof clear);
    } else {
        HvObject *src = [HvObject new];
        src->entry[0] = tag == 300 ? OBJ_BUFFER : OBJ_TEXTURE;
        memcpy(taskData + 128 + 5 * 12, src->entry, 12);
        [objects setObject:src forRef:5];
        id<MTLBuffer> bytesIn = [r->device newBufferWithLength:alphaPitch * width options:MTLResourceStorageModeShared];
        memset(bytesIn.contents, 128, bytesIn.length);
        MTLSize size = MTLSizeMake(width, width, 1);
        if (partial) {
            MTLOrigin from = MTLOriginMake(13, 27, 0), to = MTLOriginMake(29, 33, 0);
            size = MTLSizeMake(192, 198, 1);
            memcpy(p + 8, &from, sizeof from);
            memcpy(p + 0x38, &to, sizeof to);
        }
        packet[0] = 5;
        packet[1] = ref;
        memcpy(p + 0x20, &size, sizeof size);
        if (tag == 300) {
            src->object = bytesIn;
            packet[4] = alphaPitch;
            packet[6] = alphaPitch * width;
        } else if (paired) {
            // A second allocation with the same XR layout as the destination.
            HvObject *temp = [HvObject new];
            temp->alloc = bytes;
            temp->fourcc = 'b3a8';
            temp->surface_w = temp->surface_h = width;
#ifdef REFERENCE
            IOSurfaceRef other = make_iosurface(temp, desc, bytes, NO);
#else
            assert(plane_layout(temp, desc, NO));
            IOSurfaceRef other = make_iosurface(temp, desc, NO);
#endif
            assert(other);
            MTLTextureDescriptor *d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:
                (MTLPixelFormat)550 width:width height:width mipmapped:NO];
            d.storageMode = MTLStorageModeShared;
            d.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead;
            src->object = [r->device newTextureWithDescriptor:d iosurface:other plane:0];
            CFRelease(other);
            assert(src->object);
            id<MTLCommandBuffer> cb = [r->queue commandBuffer];
            MTLRenderPassDescriptor *pass = [MTLRenderPassDescriptor new];
            pass.colorAttachments[0].texture = src->object;
            pass.colorAttachments[0].loadAction = MTLLoadActionClear;
            pass.colorAttachments[0].storeAction = MTLStoreActionStore;
            pass.colorAttachments[0].clearColor = MTLClearColorMake(1, 0, 0, 0.5);
            [[cb renderCommandEncoderWithDescriptor:pass] endEncoding];
            [cb commit];
            [cb waitUntilCompleted];
            assert(cb.status == MTLCommandBufferStatusCompleted);
            IOSurfaceRef input = ((id<MTLTexture>)src->object).iosurface;
            assert(input && IOSurfaceLock(input,kIOSurfaceLockReadOnly,NULL)==KERN_SUCCESS);
            memcpy(&expected, IOSurfaceGetBaseAddressOfPlane(input,0), 4);
            assert(expected != 0);
            const uint8_t *initial = IOSurfaceGetBaseAddressOfPlane(input,1);
            for (unsigned y=0; y<width; ++y)
                for (unsigned x=0; x<width; ++x)
                    assert(initial[y*IOSurfaceGetBytesPerRowOfPlane(input,1)+x] == 128);
            assert(IOSurfaceUnlock(input,kIOSurfaceLockReadOnly,NULL)==KERN_SUCCESS);
        } else {
            MTLTextureDescriptor *d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:
                MTLPixelFormatR8Unorm width:width height:width mipmapped:NO];
            d.storageMode = MTLStorageModeShared;
            id<MTLTexture> srcTexture = [r->device newTextureWithDescriptor:d];
            [srcTexture replaceRegion:MTLRegionMake2D(0,0,width,width) mipmapLevel:0
                            withBytes:bytesIn.contents bytesPerRow:alphaPitch];
            src->object = srcTexture;
        }
        assert(src->object);
    }
    uint32_t prefix[] = {len + 8, tag == 26 ? 0 : 2, tag, len + 8};
    memcpy(taskData + 2048, prefix, sizeof prefix);
    memcpy(taskData + 2048 + sizeof prefix, packet, len);
    uint32_t command[] = {1, 1, 1, ref, flags, 2048, 0, len + sizeof prefix, 0};
    assert([r exec:command length:sizeof command channel:12 stamp:34]);
    assert(!dispatch_group_wait(r->completions, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)));
    assert(completed == 1 && !r->failed);
    IOSurfaceRef io = target->surface->iosurface;
    assert(IOSurfaceLock(io, kIOSurfaceLockReadOnly, NULL) == KERN_SUCCESS);
    unsigned good = 0, correctHost = 0, rgbHost = 0, rgbGuest = 0;
    const uint8_t *color = IOSurfaceGetBaseAddressOfPlane(io, 0);
    size_t colorRow = IOSurfaceGetBytesPerRowOfPlane(io, 0);
    const uint8_t *plane = IOSurfaceGetBaseAddressOfPlane(io, 1);
    size_t pitchIn = IOSurfaceGetBytesPerRowOfPlane(io, 1);
    for (unsigned y = 0; y < width; ++y) {
        for (unsigned x = 0; x < width; ++x) {
            BOOL copied = !partial || (x >= 29 && x < 221 && y >= 33 && y < 231);
            uint8_t want = copied ? 128 : 0;
            correctHost += plane[y*pitchIn+x] == want;
            if (expected) {
                unsigned word;
                memcpy(&word, color + y*colorRow + x*4, 4);
                rgbHost += word == (copied ? expected : 0);
                memcpy(&word, pixels + y*colorPitch + x*4, 4);
                rgbGuest += word == (copied ? expected : 0);
            }
            good += pixels[alphaOff+y*alphaPitch+x] == want;
        }
        for (unsigned x = width; x < alphaPitch; ++x) assert(!pixels[alphaOff+y*alphaPitch+x]);
    }
    unsigned first = plane[0];
    assert(IOSurfaceUnlock(io, kIOSurfaceLockReadOnly, NULL) == KERN_SUCCESS);
    fprintf(stderr, "Sync comparison: tag=%u paired=%d flags=%u host=%u guest=%u matching=%u/123904 correctHost=%u rgbHost=%u rgbGuest=%u\n",
        tag, paired, flags, first, pixels[alphaOff], good, correctHost, rgbHost, rgbGuest);
    assert(good == width * width && correctHost == good);
    if (expected) assert(rgbHost == good && rgbGuest == good);
}

int main(void) {
    vm_address_t base = 0;
    assert(vm_allocate(mach_task_self(), &base, ramBytes, VM_FLAGS_ANYWHERE) == KERN_SUCCESS);
    ram = (uint8_t *)base;
    for (unsigned flags = 4; flags <= 6; flags += 2) {
        @autoreleasepool { measure(26, YES, flags, NO); }
        @autoreleasepool { measure(26, NO, flags, NO); }
        @autoreleasepool { measure(300, NO, flags, NO); }
        @autoreleasepool { measure(303, NO, flags, NO); }
        @autoreleasepool { measure(303, YES, flags, NO); }
        @autoreleasepool { measure(303, YES, flags, YES); }
    }
    puts("WebKit sync: 12 render, copy, partial rectangle and opacity checks passed");
    assert(vm_deallocate(mach_task_self(), base, ramBytes) == KERN_SUCCESS);
    return 0;
}

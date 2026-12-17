#import "pvg_metal.m"
#include <assert.h>
/* A partial final row, two independent mappings, alpha and untouched padding.
   Real blits on the worker's command queue, read only after completion. */
int main(void) { @autoreleasepool {
    id<MTLDevice> gpu = MTLCreateSystemDefaultDevice();
    id<MTLCommandQueue> queue = [gpu newCommandQueue];
    HvObject *owner = [HvObject new];
    owner->parent = [HvObject new];
    enum { W = 102, H = 102, pitch = 416, offset = 16, bytes = offset + (H-1)*pitch + 4*W };
    assert(hv_pvg_linear_layout(W,H,4,offset,pitch,bytes,64) == HV_PVG_LINEAR_COPY);
    owner->linear_offset = offset;
    owner->linear_row = pitch;
    MTLTextureDescriptor *d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:W height:H mipmapped:NO];
    d.storageMode = MTLStorageModePrivate;
    d.usage = MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite;
    owner->object = [gpu newTextureWithDescriptor:d];
    assert(owner->object);
    for (int round = 0; round < 2; round++) {
        id<MTLBuffer> in = [gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
        id<MTLBuffer> out = [gpu newBufferWithLength:bytes options:MTLResourceStorageModeShared];
        assert(in && out);
        memset(in.contents, 0x5a, bytes);
        memset(out.contents, 0x5a, bytes);
        for (int y=0;y<H;y++) for (int x=0;x<W;x++) {
            uint8_t *p = (uint8_t *)in.contents + offset + y*pitch + 4*x;
            p[0] = x; p[1] = y; p[2] = round; p[3] = (x+y+round)&255;
        }
        id<MTLCommandBuffer> cb = [queue commandBuffer];
        id<MTLBlitCommandEncoder> enc = [cb blitCommandEncoder];
        owner->parent->object = in;
        copy_linear_pixels(enc,nil,0,owner,NO);
        owner->parent->object = out;
        copy_linear_pixels(enc,nil,0,owner,YES);
        [enc endEncoding]; [cb commit]; [cb waitUntilCompleted];
        assert(cb.status == MTLCommandBufferStatusCompleted);
        assert(!memcmp(in.contents, out.contents, bytes));
    }
    puts("Linear replay: two mappings, BGRA, alpha, pitch and partial final row passed");
    return 0;
}}

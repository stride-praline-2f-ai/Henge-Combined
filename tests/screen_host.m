#import "pvg_metal.m"
#include <assert.h>
#include <unistd.h>
static void check_glyph_leases(id<MTLDevice> gpu) {
    HvGlyphPool *pool = [HvGlyphPool new];
    NSData *key = [@"layout A / pages 1,2,3" dataUsingEncoding:NSUTF8StringEncoding];
    NSData *remap = [@"layout A / pages 1,9,3" dataUsingEncoding:NSUTF8StringEncoding];
    id<MTLSharedEvent> gate = [gpu newSharedEvent];
    id<MTLCommandQueue> q = [gpu newCommandQueue];
    assert(gate && q);
    __weak HvGlyphLease *inflight;
    id<MTLTexture> texture = [gpu newTextureWithDescriptor:
        [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:24 height:24 mipmapped:NO]];
    assert(texture);
    @autoreleasepool {
        id<MTLCommandBuffer> cb = [q commandBuffer];
        @autoreleasepool {
            HvGlyphLease *lease = glyph_acquire(pool, key);
            lease->image = texture;
            inflight = lease;
            [cb encodeWaitForEvent:gate value:1];
            [lease retainUntilDone:cb];
            [cb commit];
        }
        HvGlyphLease *busy = glyph_acquire(pool, key);
        assert(inflight && !busy->image);
        gate.signaledValue = 1;
        [cb waitUntilCompleted];
        assert(cb.status == MTLCommandBufferStatusCompleted);
    }
    for (int attempt = 0; inflight && attempt < 500; ++attempt) usleep(1000);
    assert(!inflight);
    @autoreleasepool {
        HvGlyphLease *miss = glyph_acquire(pool, remap);
        assert(!miss->image);
        HvGlyphLease *hit = glyph_acquire(pool, key);
        assert(hit->image == texture);
        [pool trim];
    }
    HvGlyphLease *empty = glyph_acquire(pool, key);
    assert(!empty->image);
    puts("Cursor pool: pending completion, remap, retirement, reuse and trim passed");
}



/* Run on a disposable runner. Do not replace or remove an existing archive. */
static double compile_presentation(id<MTLDevice> gpu) {
    HvReplay *r = [HvReplay new];
    r->device = gpu;
    r->complaints = [NSMutableSet set];
    double start = now_seconds();
    assert([r prepareScreenForLayer:nil]);
    assert(r->screen_pipe && r->linear_pipe && r->cursor_pipe);
    return 1000 * (now_seconds() - start);
}

int main(void) { @autoreleasepool {
    id<MTLDevice> gpu = MTLCreateSystemDefaultDevice();
    assert(gpu);
    check_glyph_leases(gpu);
    unsetenv("HV_PVG_ARCHIVE");
    NSURL *path = nil;
    assert(!screen_archive(gpu, &path) && !path);
    double control = compile_presentation(gpu);
    setenv("HV_PVG_ARCHIVE","1",1);
    assert(screen_archive(gpu, &path) && path);
    NSFileManager *fm = NSFileManager.defaultManager;
    assert(![fm fileExistsAtPath:path.path]);
    double cold = compile_presentation(gpu);
    NSDictionary *attrs = [fm attributesOfItemAtPath:path.path error:NULL];
    assert(attrs.fileSize && attrs.fileSize <= (8u<<20));
    NSURL *warm_path = nil;
    assert(screen_archive(gpu, &warm_path) && !warm_path);
    double warm = compile_presentation(gpu);
    unsetenv("HV_PVG_ARCHIVE");
    assert(!screen_archive(gpu, &warm_path) && !warm_path);
    printf("Metal archive: disabled, cold, warm, disabled passed. Bytes %llu, pipeline setup ms %.3f/%.3f/%.3f\n",
           attrs.fileSize,control,cold,warm);
    return 0;
}}

#import "pvg_metal.m"
#include <assert.h>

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

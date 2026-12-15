/* Scroll an irregular opacity pattern between XR surfaces, retire the
   destination and sample it in a second task through a real Metal shader. */
#define main previous_metal_test
#import "test_web_tile.m"
#undef main

static unsigned opacity(unsigned x, unsigned y) {
    return (17*x + 37*y + 5) & 255;
}

static unsigned output_alpha(unsigned x, unsigned y) {
    return x >= 29 && x < 221 && y >= 33 && y < 231 ? opacity(x-16, y-6) : 0;
}

/* Read the remapped paired texture as a compositor would. Half opacity
   distinguishes real alpha from either a missing plane or an opaque default. */
static void sample_scrolled(HvReplay *r, id<MTLTexture> texture) {
    NSString *source = @"#include <metal_stdlib>\nusing namespace metal;\n"
        "kernel void verify(texture2d<float, access::sample> tile [[texture(0)]],"
        "device float4 *result [[buffer(0)]], uint2 pos [[thread_position_in_grid]]) {"
        "constexpr sampler s(coord::pixel, filter::nearest);"
        "result[pos.y*tile.get_width()+pos.x]=tile.sample(s,float2(pos)+0.5f);}";
    NSError *error = nil;
    id<MTLLibrary> lib = [r->device newLibraryWithSource:source options:nil error:&error];
    if (!lib) NSLog(@"%@", error);
    assert(lib);
    id<MTLComputePipelineState> state = [r->device newComputePipelineStateWithFunction:
        [lib newFunctionWithName:@"verify"] error:&error];
    assert(state);
    NSUInteger count = texture.width * texture.height;
    id<MTLBuffer> buffer = [r->device newBufferWithLength:count * 4 * sizeof(float) options:MTLResourceStorageModeShared];
    id<MTLCommandBuffer> cb = [r->queue commandBuffer];
    id<MTLComputeCommandEncoder> encoder = [cb computeCommandEncoder];
    [encoder setComputePipelineState:state];
    [encoder setTexture:texture atIndex:0];
    [encoder setBuffer:buffer offset:0 atIndex:0];
    [encoder dispatchThreads:MTLSizeMake(texture.width, texture.height, 1) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
    [encoder endEncoding];
    [cb commit];
    [cb waitUntilCompleted];
    assert(cb.status == MTLCommandBufferStatusCompleted);
    const float *values = buffer.contents;
    for (NSUInteger i = 0; i < count; ++i, values += 4) {
        unsigned x = i % texture.width, y = i / texture.width;
        assert(fabsf(values[3] - output_alpha(x,y) / 255.f) < 0.001f);
        if (output_alpha(x,y)) {
            assert(fabsf(values[0]-1.f) < 0.01f);
            assert(fabsf(values[1]) < 0.01f && fabsf(values[2]) < 0.01f);
        }
    }
}

static void scroll(void) {
    @autoreleasepool { webkit_pass(); }
    completed = 0;
    unsigned red;
    memcpy(&red, ram + 2*span, 4);
    assert(red);
    memset(ram + 2*span, 0, ramBytes - 2*span);
    HvReplay *r = [HvReplay new];
    r->device = MTLCreateSystemDefaultDevice();
    r->queue = [r->device newCommandQueue];
    r->surfaces = [NSMutableDictionary new];
    r->mapped_textures = [NSMutableDictionary new];
    r->planar = [NSMutableDictionary new];
    HvTaskObjectTable *objects = [r taskTable:1];
    r->worker = dispatch_queue_create("scroll", DISPATCH_QUEUE_SERIAL);
    r->completions = dispatch_group_create();
    HvObject *target = [r object:1 task:1];
    assert(target && target->paired_view);
    IOSurfaceRef io = make_iosurface(target->surface, desc, NO);
    assert(io && IOSurfaceLock(io, 0, NULL) == KERN_SUCCESS);
    for (unsigned y = 0; y < 352; ++y) {
        uint8_t *color = (uint8_t *)IOSurfaceGetBaseAddressOfPlane(io,0) + y*IOSurfaceGetBytesPerRowOfPlane(io,0);
        uint8_t *alpha = (uint8_t *)IOSurfaceGetBaseAddressOfPlane(io,1) + y*IOSurfaceGetBytesPerRowOfPlane(io,1);
        for (unsigned x = 0; x < 352; ++x) {
            memcpy(color+x*4, &red, 4);
            alpha[x] = opacity(x,y);
        }
    }
    assert(IOSurfaceUnlock(io, 0, NULL) == KERN_SUCCESS);
    HvObject *src = [HvObject new];
    src->entry[0] = OBJ_TEXTURE;
    memcpy(taskData+128+5*12, src->entry, 12);
    [objects setObject:src forRef:5];
    MTLTextureDescriptor *d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:
        (MTLPixelFormat)550 width:352 height:352 mipmapped:NO];
    d.storageMode = MTLStorageModeShared;
    d.usage = MTLTextureUsageShaderRead | MTLTextureUsageRenderTarget;
    src->object = [r->device newTextureWithDescriptor:d iosurface:io plane:0];
    CFRelease(io);
    assert(src->object);
    uint32_t packet[0x58/4] = {5,1};
    MTLOrigin from = MTLOriginMake(13,27,0), to = MTLOriginMake(29,33,0);
    MTLSize size = MTLSizeMake(192,198,1);
    memcpy((uint8_t *)packet+8,&from,sizeof from);
    memcpy((uint8_t *)packet+0x20,&size,sizeof size);
    memcpy((uint8_t *)packet+0x38,&to,sizeof to);
    uint32_t prefix[] = {sizeof packet + 8, 2, 303, sizeof packet + 8};
    memcpy(taskData+2048,prefix,sizeof prefix);
    memcpy(taskData+2048+sizeof prefix,packet,sizeof packet);
    uint32_t cmd[] = {1,1,1,1,4,2048,0,sizeof prefix + sizeof packet,0};
    assert([r exec:cmd length:sizeof cmd channel:12 stamp:34]);
    assert(!dispatch_group_wait(r->completions, dispatch_time(DISPATCH_TIME_NOW, 10*NSEC_PER_SEC)));
    assert(completed == 1 && !r->failed && r->paired_copies == 1 && r->native_copies == 0);
    for (unsigned y=0; y<352; ++y)
        for (unsigned x=0; x<352; ++x)
            assert(ram[36*span + 512*y+x] == output_alpha(x,y));
    [r retireSurface:1];
    assert(!r->planar.count);
    HvObject *reader = [r object:3 task:2];
    assert(reader && reader->paired_view && reader->surface->planes != target->surface->planes);
    sample_scrolled(r,reader->object);
    [r retireSurface:2];
    assert(!r->planar.count);
    puts("XR scroll: guest bytes and second-task shader matched all 123904 alpha samples after remap");
}

int main(void) {
    vm_address_t base = 0;
    assert(vm_allocate(mach_task_self(), &base, ramBytes, VM_FLAGS_ANYWHERE) == KERN_SUCCESS);
    ram = (uint8_t *)base;
    @autoreleasepool { scroll(); }
    assert(vm_deallocate(mach_task_self(), base, ramBytes) == KERN_SUCCESS);
    return 0;
}

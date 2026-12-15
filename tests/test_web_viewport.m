#define main previous_metal_test
#import "test_web_tile.m"
#undef main


/* A WKWebView snapshot supplied by capture_page.m. Rendered text,
   shapes and scroll changes enter the same serialized command as a
   352 x 352 b3a8 tile. RGB10_XR has zero at 384 and white at 894. */
static uint8_t rgba[352][352][4];
static unsigned output_alpha(unsigned x, unsigned y) {
    return rgba[y][x][3];
}
static unsigned word(unsigned x, unsigned y) {
    unsigned v = 0;
    for (int c=0; c<3; c++) v = (v<<10) | (384 + 2*rgba[y][x][c]);
    return v;
}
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
        for (int c = 0; c < 3; ++c)
            assert(fabsf(values[c] - rgba[y][x][c]/255.f) < 0.002f);
    }
}

static void scroll(void) {
    completed = 0;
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
            red = word(x,y);
            memcpy(color+x*4, &red, 4);
            alpha[x] = output_alpha(x,y);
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
    MTLOrigin from = MTLOriginMake(0,0,0), to = MTLOriginMake(0,0,0);
    MTLSize size = MTLSizeMake(352,352,1);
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
        {
            unsigned rgb;
            memcpy(&rgb, ram + 2*span + 1536*y + 4*x, 4);
            assert(rgb == word(x,y));
            assert(ram[36*span + 512*y+x] == output_alpha(x,y));
        }
    [r retireSurface:1];
    assert(!r->planar.count);
    HvObject *reader = [r object:3 task:2];
    assert(reader && reader->paired_view && reader->surface->planes != target->surface->planes);
    sample_scrolled(r,reader->object);
    [r retireSurface:2];
    assert(!r->planar.count);
    puts("WebKit round trip: guest pixels and second-task GPU matched all 123904 RGBA samples");
}

int main(int argc, char **argv) {
    assert(argc == 3);
    vm_address_t base = 0;
    assert(vm_allocate(mach_task_self(), &base, ramBytes, VM_FLAGS_ANYWHERE) == KERN_SUCCESS);
    ram = (uint8_t *)base;
    for (int i=1; i<argc; ++i) @autoreleasepool {
        FILE *in = fopen(argv[i],"rb");
        size_t n = PAGE_W*PAGE_H*4;
        uint8_t *source = malloc(n);
        assert(source && in && fread(source,1,n,in)==n && fgetc(in)==EOF);
        fclose(in);
        printf("Replaying %s\n",argv[i]);
        unsigned long verified = 0;
        unsigned tiles = 0;
        for (unsigned y=0; y<PAGE_H; y+=352)
            for (unsigned x=0; x<PAGE_W; x+=352) @autoreleasepool {
                unsigned w = MIN(PAGE_W-x,352u), h = MIN(PAGE_H-y,352u);
                memset(rgba,0,sizeof rgba);
                for (unsigned row=0; row<h; row++)
                    memcpy(rgba[row],source + ((y+row)*PAGE_W+x)*4,w*4);
                scroll();
                verified += w*h;
                tiles++;
            }
        assert(verified == PAGE_W*PAGE_H);
        printf("Viewport %ux%u frame %d passed: %lu source pixels, %u tiles including padded edges\n",PAGE_W,PAGE_H,i,verified,tiles);
        free(source);
    }
    assert(vm_deallocate(mach_task_self(), base, ramBytes) == KERN_SUCCESS);
    return 0;
}

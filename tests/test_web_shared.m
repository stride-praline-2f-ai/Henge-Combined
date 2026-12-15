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

enum { pitch = 256, side = 64, span = 16384, ramBytes = 140 * span };
enum { commandOffset = 3072 };
static uint8_t *ram, desc[0x400], records[3][0x400], taskData[4096];

static unsigned completed;
void web_complete(HvPvgLite *p, uint32_t channel, uint32_t stamp) {
    (void)p;
    assert(channel == 12 && stamp == 34);
    completed++;
}

const uint8_t *web_descriptor(HvPvgLite *p, uint32_t mapping) {
    (void)p;
    return mapping >= 1 && mapping <= 6 ? records[(mapping-1)/2] : NULL;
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

/* A WKWebView snapshot supplied by capture_page.m. Rendered text,
   shapes and scroll changes enter the same serialized command as a
   352 x 352 b3a8 tile. RGB10_XR has zero at 384 and white at 894. */
static uint8_t rgba[352][352][4];
static unsigned output_alpha(unsigned x, unsigned y) {
    return rgba[y][x][3];
}
static unsigned sample_bound(HvReplay *r, const char *stage) {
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
    NSUInteger count = 352 * 352;
    id<MTLBuffer> buffer = [r->device newBufferWithLength:count * 4 * sizeof(float) options:MTLResourceStorageModeShared];
    id<MTLCommandBuffer> cb = [r->queue commandBuffer];
    id<MTLComputeCommandEncoder> encoder = [cb computeCommandEncoder];
    [encoder setComputePipelineState:state];
    uint32_t bind[] = {0, 1, 3};
    [r compute:encoder tag:206 rec:(Rec){(uint8_t *)bind, sizeof bind} task:2];
    [encoder setBuffer:buffer offset:0 atIndex:0];
    [encoder dispatchThreads:MTLSizeMake(352,352, 1) threadsPerThreadgroup:MTLSizeMake(8, 8, 1)];
    [encoder endEncoding];
    [cb commit];
    [cb waitUntilCompleted];
    assert(cb.status == MTLCommandBufferStatusCompleted);
    const float *values = buffer.contents;

    unsigned bad = 0, transparent = 0;
    for (NSUInteger i = 0; i < count; ++i, values += 4) {
        unsigned x = i % 352, y = i / 352;
        BOOL ok = fabsf(values[3] - output_alpha(x,y) / 255.f) < 0.001f;
        transparent += values[3] < 0.001f;
        for (int c=0; c<3; ++c) ok &= fabsf(values[c] - rgba[y][x][c]/255.f) < 0.002f;
        if (!ok) bad++;
    }
    fprintf(stderr,"Frame %s: %u wrong RGBA pixels, %u transparent of 123904\n",stage,bad,transparent);
    return bad;
}

// Run the regular render encoder in a serialized exec, ending with a
// fullscreen triangle. Only the compiled program and output are fixtures.
static void prepare_render(HvReplay *r, unsigned task) {
    NSString *src = @"#include <metal_stdlib>\nusing namespace metal;\n"
        "vertex float4 vs(uint i [[vertex_id]]) {"
        "return float4(i==1?3.0f:-1.0f,i==2?3.0f:-1.0f,0,1);}"
        "fragment float4 fs(float4 p [[position]],texture2d<float> tile [[texture(0)]]) {"
        "constexpr sampler s(coord::pixel, filter::nearest);return tile.sample(s,p.xy);}";
    NSError *error = nil;
    id<MTLLibrary> lib = [r->device newLibraryWithSource:src options:nil error:&error];
    if (!lib) NSLog(@"%@", error);
    assert(lib);
    MTLRenderPipelineDescriptor *pipe = [MTLRenderPipelineDescriptor new];
    pipe.vertexFunction = [lib newFunctionWithName:@"vs"];
    pipe.fragmentFunction = [lib newFunctionWithName:@"fs"];
    pipe.colorAttachments[0].pixelFormat = task == 1 ? (MTLPixelFormat)550 : MTLPixelFormatRGBA8Unorm;
    MTLTextureDescriptor *d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:
        MTLPixelFormatRGBA8Unorm width:352 height:352 mipmapped:NO];
    d.usage = task == 1 ? MTLTextureUsageShaderRead : MTLTextureUsageRenderTarget;
    d.storageMode = MTLStorageModeShared;
    for (uint32_t ref = 5; ref <= 6; ++ref) {
        HvObject *o = [HvObject new];
        o->entry[0] = ref == 5 ? OBJ_TEXTURE : OBJ_SERIALIZED;
        memcpy(taskData+128+ref*12,o->entry,12);
        if (ref == 5) o->object = [r->device newTextureWithDescriptor:d];
        else o->object = [r->device newRenderPipelineStateWithDescriptor:pipe error:&error];
        if (!o->object) NSLog(@"%@", error);
        assert(o->object);
        #ifdef PRIOR
        r->tasks[@(task)][@(ref)] = o;
        #else
        [[r taskTable:task] setObject:o forRef:ref];
        #endif
    }
}

static unsigned draw_frame(HvReplay *r, BOOL declared, const char *name, unsigned task) {
    uint32_t packet[0x248/4] = {0};
    packet[0x4c/4] = task == 1 ? 1 : 5;
    uint16_t actions[] = {MTLLoadActionClear, MTLStoreActionStore};
    memcpy((uint8_t *)packet + 0x4c + 20, actions, sizeof actions);
    uint32_t draw[] = {116,12,6, 114,20,0,1,task==1 ? 5 : 3, 0,28,MTLPrimitiveTypeTriangle,0,0,3,0};
    uint32_t header[] = {8 + sizeof packet + sizeof draw,0,26,8 + sizeof packet};
    assert(commandOffset + sizeof header + sizeof packet + sizeof draw <= sizeof taskData);
    uint8_t *dst = taskData + commandOffset;
    memcpy(dst,header,sizeof header);
    memcpy(dst+sizeof header,packet,sizeof packet);
    memcpy(dst+sizeof header+sizeof packet,draw,sizeof draw);
    uint32_t cmd[] = {task, declared ? 1 : 0, 1, task==1 ? 1 : 3,0, commandOffset,0,header[0]+8,0};
    if (!declared) memmove(cmd+3, cmd+5, 16);
#ifdef PRIOR
    r->current_epoch = hv_gpu_epoch_next(&r->command_epoch);
#endif
    assert([r exec:cmd length:declared ? sizeof cmd : sizeof cmd-8 channel:12 stamp:34]);
    if (task == 1) return 0; // immediately submit the consumer
    assert(!dispatch_group_wait(r->completions, dispatch_time(DISPATCH_TIME_NOW, 10*NSEC_PER_SEC)));
    uint8_t *out = malloc(sizeof rgba);
    assert(out);
    id<MTLTexture> tex = [r get:5 task:2];
    [tex getBytes:out bytesPerRow:352*4 fromRegion:MTLRegionMake2D(0,0,352,352) mipmapLevel:0];
    unsigned wrong = 0, transparent = 0;
    for (unsigned i=0; i<352*352; i++) {
        wrong += memcmp(out+4*i, (uint8_t *)rgba+4*i, 4) != 0;
        transparent += out[4*i+3] == 0;
    }
    free(out);
    fprintf(stderr,"Draw %s: %u wrong RGBA pixels, %u transparent of 123904\n",name,wrong,transparent);
    return wrong + sample_bound(r,name);
}

static unsigned refresh(char **argv) {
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
    HvReplay *r = [HvReplay new];
    r->device = MTLCreateSystemDefaultDevice();
    r->queue = [r->device newCommandQueue];
    r->surfaces = [NSMutableDictionary new];
    r->mapped_textures = [NSMutableDictionary new];
    r->planar = [NSMutableDictionary new];

#ifdef PRIOR
    r->tasks = [NSMutableDictionary new];
    r->tasks[@1] = [NSMutableDictionary new];
    r->tasks[@2] = [NSMutableDictionary new];
    r->command_pool = [HvCommandPool new];
    r->batch_cache = YES;
    r->copy_full = YES;
    r->complaints = [NSMutableSet new];
#elif !defined(COMBINED)
    r->planar_uses = [NSMutableDictionary new];
    r->planar_hashes = [NSMutableDictionary new];
#endif
    r->completions = dispatch_group_create();
    prepare_render(r,1);
    prepare_render(r,2);
    for (unsigned i=0; i<3; ++i) {
        unsigned base = 1 + 46*i;
        uint32_t *pfns = (uint32_t *)(ram + base*span);
        for (unsigned j=0; j<45; j++) pfns[j] = 4*(base+1+j) + 1;
        memcpy(records[i],desc,sizeof desc);
        uint32_t list = 4*base+1;
        memcpy(records[i],&list,4);
    }
    // This fixture matches the observed aggregate counts. The order and
    // flags are synthetic. Only task 1 sees the original WKWebView pixels.
    unsigned errors = 0;
    for (unsigned n=0; n<5; ++n) @autoreleasepool {
        uint64_t producer = 1 + 2*(n/2), consumer = producer;
        memcpy(taskData+512+128,&producer,8);
        memcpy(taskData+512+128*3,&consumer,8);
        // One allocation, one mapping and two views. Move the descriptors
        // when the mapping changes. This case needs no cache invalidation fix.
        uint32_t addr1 = 512+128*(7+2*(n/2)), addr2 = addr1+128;
        assert(addr2 + 96 <= commandOffset);
        memcpy(taskData+addr1,taskData+512+128,96);
        memcpy(taskData+addr2,taskData+512+128*3,96);
        memcpy(taskData+128+12+4,&addr1,4);
        memcpy(taskData+128+36+4,&addr2,4);
        FILE *in = fopen(argv[1+n%2],"rb");
        assert(in && fread(rgba,1,sizeof rgba,in)==sizeof rgba && fgetc(in)==EOF);
        fclose(in);
        id<MTLTexture> input = [r get:5 task:1];
        [input replaceRegion:MTLRegionMake2D(0,0,352,352) mipmapLevel:0 withBytes:rgba bytesPerRow:352*4];
        errors += draw_frame(r,YES,"producer",1);
        for (unsigned read=0; read<3; ++read)
            errors += draw_frame(r,read==1,"consumer",2);
        uint8_t *pixels = ram + (2+46*(n/2))*span;
        unsigned lost=0;
        for (unsigned y=0; y<352; y++) for (unsigned x=0; x<352; x++)
            lost += pixels[34*span+512*y+x] != 255;
        fprintf(stderr,"Render %u: %u guest opacity errors, %u accumulated shader errors\n",n+1,lost,errors);
        errors += lost;
    }
#ifdef COMBINED
    [r reportXR];
#endif
    assert(!r->failed && r->draws==20 && completed==20 && r->planar.count==3);
#ifdef COMBINED
    assert(r->xr_binds==30 && r->xr_stores==5 && r->xr_views==6);
    assert(!r->surface_blits && !r->paired_copies && !r->split_stores && !r->native_copies && !r->xr_handoffs);
    for (unsigned i=1; i<=6; ++i) [r retireSurface:i];
    assert(!r->planar.count);
#endif
    return errors;
}

int main(int argc, char **argv) {
    assert(argc == 3);
    vm_address_t base = 0;
    assert(vm_allocate(mach_task_self(), &base, ramBytes, VM_FLAGS_ANYWHERE) == KERN_SUCCESS);
    ram = (uint8_t *)base;
    unsigned errors;
    @autoreleasepool { errors = refresh(argv); }
    assert(vm_deallocate(mach_task_self(), base, ramBytes) == KERN_SUCCESS);
    return errors ? 1 : 0;
}

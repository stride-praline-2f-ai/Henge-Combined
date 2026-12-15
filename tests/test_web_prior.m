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

enum { pitch = 256, side = 64, span = 16384, ramBytes = 94 * span };
static uint8_t *ram, desc[0x400], second[0x400], taskData[4096];

static unsigned completed;
void web_complete(HvPvgLite *p, uint32_t channel, uint32_t stamp) {
    (void)p;
    assert(channel == 12 && stamp == 34);
    completed++;
}

const uint8_t *web_descriptor(HvPvgLite *p, uint32_t mapping) {
    (void)p;
    return mapping == 1 || mapping == 2 ? desc : mapping == 3 ? second : NULL;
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
static unsigned word(unsigned x, unsigned y) {
    unsigned v = 0;
    for (int c=0; c<3; c++) v = (v<<10) | (384 + 2*rgba[y][x][c]);
    return v;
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

static void upload(const char *file, uint8_t *pixels) {
    FILE *in = fopen(file,"rb");
    assert(in && fread(rgba, 1, sizeof rgba, in)==sizeof rgba && fgetc(in)==EOF);
    fclose(in);
    for (unsigned y=0; y<352; y++) for (unsigned x=0; x<352; x++) {
        unsigned v = word(x,y);
        memcpy(pixels + 1536*y + 4*x, &v, 4);
        pixels[34*span+512*y+x] = output_alpha(x,y);
    }
}

// Run the regular render encoder in a serialized exec, ending with a
// fullscreen triangle. Only the compiled program and output are fixtures.
static void prepare_render(HvReplay *r) {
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
    pipe.colorAttachments[0].pixelFormat = MTLPixelFormatRGBA8Unorm;
    MTLTextureDescriptor *d = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:
        MTLPixelFormatRGBA8Unorm width:352 height:352 mipmapped:NO];
    d.usage = MTLTextureUsageRenderTarget;
    d.storageMode = MTLStorageModeShared;
    for (uint32_t ref = 5; ref <= 6; ++ref) {
        HvObject *o = [HvObject new];
        o->entry[0] = ref == 5 ? OBJ_TEXTURE : OBJ_SERIALIZED;
        memcpy(taskData+128+ref*12,o->entry,12);
        if (ref == 5) o->object = [r->device newTextureWithDescriptor:d];
        else o->object = [r->device newRenderPipelineStateWithDescriptor:pipe error:&error];
        if (!o->object) NSLog(@"%@", error);
        assert(o->object);
        r->tasks[@2][@(ref)] = o;
    }
}

static unsigned draw_frame(HvReplay *r, BOOL declared, const char *name) {
    uint32_t packet[0x248/4] = {0};
    packet[0x4c/4] = 5;
    uint16_t actions[] = {MTLLoadActionClear, MTLStoreActionStore};
    memcpy((uint8_t *)packet + 0x4c + 20, actions, sizeof actions);
    uint32_t draw[] = {116,12,6, 114,20,0,1,3, 0,28,MTLPrimitiveTypeTriangle,0,0,3,0};
    uint32_t header[] = {8 + sizeof packet + sizeof draw,0,26,8 + sizeof packet};
    uint8_t *dst = taskData + 2048;
    memcpy(dst,header,sizeof header);
    memcpy(dst+sizeof header,packet,sizeof packet);
    memcpy(dst+sizeof header+sizeof packet,draw,sizeof draw);
    uint32_t cmd[] = {2, declared ? 1 : 0, 1, 3,0, 2048,0,header[0]+8,0};
    if (!declared) memmove(cmd+3, cmd+5, 16);
    r->current_epoch = hv_gpu_epoch_next(&r->command_epoch);
    assert([r exec:cmd length:declared ? sizeof cmd : sizeof cmd-8 channel:12 stamp:34]);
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

static void advance(HvReplay *r, BOOL declared) {
    uint32_t cmd[] = {2, declared ? 1 : 0, 0, 3, 0};
    r->current_epoch = hv_gpu_epoch_next(&r->command_epoch);
    assert([r exec:cmd length:sizeof cmd channel:12 stamp:34]);
    assert(!dispatch_group_wait(r->completions, dispatch_time(DISPATCH_TIME_NOW, 10*NSEC_PER_SEC)));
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
    uint32_t *pages = (uint32_t *)(ram + span);
    for (unsigned k = 0; k < bytes / span; k++) pages[k] = 9 + k * 4;
    uint8_t *pixels = ram + 2 * span;

    HvReplay *r = [HvReplay new];
    r->device = MTLCreateSystemDefaultDevice();
    r->queue = [r->device newCommandQueue];
    r->surfaces = [NSMutableDictionary new];
    r->mapped_textures = [NSMutableDictionary new];
    r->planar = [NSMutableDictionary new];
    r->tasks = [NSMutableDictionary new];
    r->tasks[@2] = [NSMutableDictionary new];
    r->command_pool = [HvCommandPool new];
    r->batch_cache = YES;
    r->copy_full = YES;
    r->complaints = [NSMutableSet new];
    fprintf(stderr,"Build 129 Metal device %s Apple9 %d, format 550 linear bytes %lu\n",
        r->device.name.UTF8String,[r->device supportsFamily:MTLGPUFamilyApple9], (unsigned long)pixel_bytes((MTLPixelFormat)550));
    r->completions = dispatch_group_create();
    uint32_t *nextPages = (uint32_t *)(ram + 47*span);
    for (unsigned k=0; k<bytes/span; k++) nextPages[k] = 48*4+1 + k*4;
    memcpy(second,desc,sizeof desc);
    uint32_t list = 47*4+1;
    memcpy(second,&list,4);
    prepare_render(r);
    upload(argv[1], pixels);
    unsigned errors = draw_frame(r, YES, "initial");
    upload(argv[2], pixels);
    errors += draw_frame(r, YES, "declared refresh");
    upload(argv[1], pixels);
    errors += draw_frame(r, NO, "binding without resource entry");
    // The original surface remains live and cleared. Reuse the descriptor
    // storage and the object reference for a new, fully opaque allocation.
    memset(pixels,0,bytes);
    memset(rgba,0,sizeof rgba);
    advance(r,YES);
    upload(argv[2], ram + 48*span);
    uint64_t mapping = 3;
    memcpy(taskData+512+128*3,&mapping,sizeof mapping);
    errors += draw_frame(r, YES, "same address, new mapping");
    // Positive control with identical content at a fresh descriptor address.
    memcpy(taskData+1536,taskData+512+128*3,100);
    uint32_t at = 1536;
    memcpy(taskData+128+12*3+4,&at,4);
    errors += draw_frame(r, YES, "moved descriptor");
    assert(!r->failed && r->draws == 5 && completed == 6);

    for (unsigned k=0; k<30; k++) @autoreleasepool {
        upload(argv[1+k%2],ram + 48*span);
        errors += draw_frame(r, k%3 == 0, "repeat");
    }

    assert(!r->failed && r->draws == 35 && completed == 36);
    if (!errors) puts("PASS live WebKit: 35 draws and 35 compute reads, all RGBA samples matched");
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

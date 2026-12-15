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

static void advance(HvReplay *r, BOOL declared) {
    uint32_t cmd[] = {2, declared ? 1 : 0, 0, 3, 0};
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

    r->completions = dispatch_group_create();
    uint32_t *nextPages = (uint32_t *)(ram + 47*span);
    for (unsigned k=0; k<bytes/span; k++) nextPages[k] = 48*4+1 + k*4;
    memcpy(second,desc,sizeof desc);
    uint32_t list = 47*4+1;
    memcpy(second,&list,4);
    upload(argv[1], pixels);
    advance(r, YES);
    unsigned errors = sample_bound(r, "initial");
    upload(argv[2], pixels);
    advance(r, YES);
    errors += sample_bound(r, "declared refresh");
    upload(argv[1], pixels);
    advance(r, NO);
    errors += sample_bound(r, "binding without resource entry");
    // The original surface remains live and cleared. Reuse the descriptor
    // storage and the object reference for a new, fully opaque allocation.
    memset(pixels,0,bytes);
    advance(r,YES);
    upload(argv[2], ram + 48*span);
    uint64_t mapping = 3;
    memcpy(taskData+512+128*3,&mapping,sizeof mapping);
    advance(r,YES);
    errors += sample_bound(r, "same address, new mapping");
    // Positive control with identical content at a fresh descriptor address.
    memcpy(taskData+1536,taskData+512+128*3,100);
    uint32_t at = 1536;
    memcpy(taskData+128+12*3+4,&at,4);
    advance(r,YES);
    errors += sample_bound(r, "moved descriptor");
    assert(!r->failed && r->xr_binds == 5 && completed == 6);
    [r reportXR];
    assert(r->xr_changes == 1 && r->extra_checks == 1 && r->extra_uploads == 1);
    assert(r->alpha_present == 5 && !r->alpha_empty && !r->alpha_pending);
    [r retireSurface:2];
    [r retireSurface:3];
    assert(!r->planar.count);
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

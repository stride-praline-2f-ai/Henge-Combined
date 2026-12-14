/* Compile from the root of the reconstructed app, with tests on the include
   path. Reuse the simulated driver from test_web_tile with real IOSurfaces.
   The production renderer, including Metal completion code, stays intact. */
#define main original_web_suite
#define hv_pvg_lite_mapper_done web_ack
#import "test_web_tile.m"
#undef main

static uint64_t last_ack;
static uint8_t received_alpha;

void web_ack(HvPvgLite *lite, uint64_t index) {
    (void)lite;
    received_alpha = ram[span + 13];
    last_ack = index;
}

static void fallback(void) {
    HvReplay *r = [HvReplay new];
    r->device = MTLCreateSystemDefaultDevice();
    r->queue = [r->device newCommandQueue];
    r->worker = dispatch_queue_create("test.mapper", DISPATCH_QUEUE_SERIAL);
    r->completions = dispatch_group_create();
    r->surfaces = [NSMutableDictionary new];
    r->mapped_textures = [NSMutableDictionary new];
    assert(r->queue);
    uint32_t header[] = {5, 'b3a8'};
    uint64_t sizes[] = {span * 2, side, side};
    memcpy(desc, header, sizeof header);
    memcpy(desc + 0x18, sizes, sizeof sizes);
    desc[0x3e] = 2;
    for (unsigned i = 0; i < 2; i++) {
        uint64_t fields[] = {i * span, 0, span, side, side, pitch, i ? 1 : 4};
        memcpy(desc + 0x88 + 0x80 * i, fields, sizeof fields);
        record(i + 1, 1, i, NO);
        record(i + 3, 2, i, YES);
    }

    HvPlanes *planes = [HvPlanes new];
    for (int i = 1; i <= 2; i++) {
        HvObject *s = [HvObject new];
        s->fourcc = 'b3a8';
        s->surface_w = s->surface_h = side;
        s->alloc = s->length = 2 * span;
        s->mapped = ram;
        s->mapping_in_buffer = YES; /* backing owned by the fixture */
        assert(plane_layout(s, desc, NO));
        if (!planes->host) planes->host = CFBridgingRelease(make_iosurface(s, desc, NO));
        assert(planes->host);
        s->planes = planes;
        s->iosurface = (IOSurfaceRef)CFRetain((__bridge CFTypeRef)planes->host);
        r->surfaces[@(i)] = s;
        sync_iosurface(s);
    }
    assert(planes->valid == 3);
    HvObject *producer = r->surfaces[@1], *consumer = r->surfaces[@2];
    HvObject *alpha = [r object:2 task:1], *other = [r object:4 task:2];
    assert(alpha->object && other->object && other->mapped_plane == 1);
    assert(((id<MTLTexture>)alpha->object).iosurface == producer->iosurface);
    id<MTLCommandBuffer> cb = [r->queue commandBuffer];
    MTLRenderPassDescriptor *pass = [MTLRenderPassDescriptor new];
    pass.colorAttachments[0].texture = alpha->object;
    pass.colorAttachments[0].loadAction = MTLLoadActionClear;
    pass.colorAttachments[0].storeAction = MTLStoreActionStore;
    pass.colorAttachments[0].clearColor = MTLClearColorMake(1, 0, 0, 1);
    [[cb renderCommandEncoderWithDescriptor:pass] endEncoding];
    memset(ram, 0x56, span);
    ram[span + 13] = 59;
    planes->generation[1] = 2;
    planes->dirty = 2;
    readback_iosurface(consumer, 1, 1);
    assert(ram[span + 13] == 59 && planes->dirty == 2);
    [r commit:cb channel:0 stamp:0 complete:NO readback:@[@[producer, @1, @2]]];
    hv_pvg_metal_unmap((__bridge HvPvgMetal *)r, 1);
    hv_pvg_metal_after_gpu((__bridge HvPvgMetal *)r, NULL, 73);
    assert(!dispatch_group_wait(r->completions, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)));
    assert(last_ack == 73 && received_alpha == 255 && producer->retired && !planes->dirty);
    for (unsigned j = 0; j < span; j++) assert(ram[j] == 0x56);
    for (unsigned y = 0; y < side; y++) {
        for (unsigned x = 0; x < pitch; x++) assert(ram[span + y * pitch + x] == (x < side ? 255 : 0));
    }
    ram[span + 13] = 41;
    readback_iosurface(producer, 1, 2); /* duplicate completion */
    assert(ram[span + 13] == 41);
    sync_iosurface(consumer);
    assert(IOSurfaceLock(consumer->iosurface, kIOSurfaceLockReadOnly, NULL) == KERN_SUCCESS);
    assert(((uint8_t *)IOSurfaceGetBaseAddressOfPlane(consumer->iosurface, 1))[13] == 41);
    IOSurfaceUnlock(consumer->iosurface, kIOSurfaceLockReadOnly, NULL);
    puts("PASS IOSurface: shared opacity, stale completion, colour preserved, CPU edit and Metal fence");
}

int main(void) {
    ram = calloc(1, 2 * span);
    assert(ram);
    @autoreleasepool { fallback(); }
    free(ram);
    return 0;
}

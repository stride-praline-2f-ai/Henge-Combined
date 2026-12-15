/* The reader reuses the first mapping ID after both producers retire.
   Defer both readbacks until after that final remap. */
#define main previous_tile_test
#import "test_web_tile.m"
#undef main

static void store_tile(HvReplay *r, HvObject *o, MTLClearColor c, dispatch_semaphore_t gate) {
    assert(o->object && o->paired_view);
    id<MTLCommandBuffer> cb = [r->queue commandBuffer];
    MTLRenderPassDescriptor *pass = [MTLRenderPassDescriptor new];
    pass.colorAttachments[0].texture = o->object;
    pass.colorAttachments[0].loadAction = MTLLoadActionClear;
    pass.colorAttachments[0].storeAction = MTLStoreActionStore;
    pass.colorAttachments[0].clearColor = c;
    [[cb renderCommandEncoderWithDescriptor:pass] endEncoding];
    NSMutableArray *stores = nil;
    queue_planes(o, YES, &stores);
    assert(stores.count == 2);
    [cb addCompletedHandler:^(id<MTLCommandBuffer> finished) {
        assert(!finished.error);
        assert(!dispatch_semaphore_wait(gate, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)));
    }];
    [r commit:cb channel:0 stamp:0 complete:NO readback:stores];
}

static void overlap(void) {
    memset(ram + 2 * span, 0, ramBytes - 2 * span);
    HvReplay *r = [HvReplay new];
    r->device = MTLCreateSystemDefaultDevice();
    r->queue = [r->device newCommandQueue];
    r->surfaces = [NSMutableDictionary new];
    r->mapped_textures = [NSMutableDictionary new];
    r->planar = [NSMutableDictionary new];
    r->completions = dispatch_group_create();
    r->worker = dispatch_queue_create("overlap", DISPATCH_QUEUE_SERIAL);
    dispatch_semaphore_t gate = dispatch_semaphore_create(0);
    __block HvObject *reader;
    dispatch_sync(r->worker, ^{
        HvObject *first = [r object:1 task:1];
        store_tile(r, first, MTLClearColorMake(0, 1, 0, 1), gate);
        [r retireSurface:1];
        HvObject *last = [r object:3 task:2];
        store_tile(r, last, MTLClearColorMake(1, 0, 0, 0.5), gate);
        [r retireSurface:2];
        reader = [r object:1 task:1];
        assert(reader != first && reader->object && !reader->surface->retired);
        HvPlanes *planes = reader->surface->planes;
        assert(planes == first->surface->planes && planes == last->surface->planes);
        assert(planes->users == 1 && planes->dirty == 3 && r->xr_handoffs == 2);
        assert(planes->generation[0] == 2 && planes->generation[1] == 2);
        dispatch_semaphore_signal(gate);
        dispatch_semaphore_signal(gate);
    });
    assert(!dispatch_group_wait(r->completions, dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC)));
    dispatch_sync(r->worker, ^{
        HvPlanes *planes = reader->surface->planes;
        assert(!r->failed && !planes->dirty && r->planar.count == 1);
        assert(!dispatch_group_wait(planes->writes, DISPATCH_TIME_NOW));
        for (unsigned y = 0; y < 352; ++y)
            for (unsigned x = 0; x < 352; ++x)
                assert(ram[36 * span + 512 * y + x] == 128);
        sample_pair(r, reader->object);
        [r retireSurface:1];
        assert(!r->planar.count);
    });
}

int main(void) {
    vm_address_t base = 0;
    assert(vm_allocate(mach_task_self(), &base, ramBytes, VM_FLAGS_ANYWHERE) == KERN_SUCCESS);
    ram = (uint8_t *)base;
    @autoreleasepool { webkit_pass(); }
    for (unsigned i = 0; i < 16; ++i) @autoreleasepool { overlap(); }
    assert(vm_deallocate(mach_task_self(), base, ramBytes) == KERN_SUCCESS);
    puts("WebKit overlap: 16 two-writer handoffs, reused mapping ID, latest opacity and cleanup passed");
    return 0;
}

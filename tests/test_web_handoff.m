/* Hold the first command buffer's completion callback while another task
   maps precisely the same ARGB tile. The previous test waited for completion
   before allowing that task to create its texture. */
#define main previous_tile_test
#import "test_web_tile.m"
#undef main

static void handoff(BOOL reopen) {
    // Reuse the verified 352px fixture and real page table, starting transparent.
    @autoreleasepool { webkit_pass(); }
    memset(ram + 2 * span, 0, ramBytes - 2 * span);
    HvReplay *r = [HvReplay new];
    r->device = MTLCreateSystemDefaultDevice();
    r->queue = [r->device newCommandQueue];
    r->surfaces = [NSMutableDictionary new];
    r->mapped_textures = [NSMutableDictionary new];
    r->planar = [NSMutableDictionary new];
    r->completions = dispatch_group_create();
    r->worker = dispatch_queue_create("handoff", DISPATCH_QUEUE_SERIAL);
    dispatch_semaphore_t gate = dispatch_semaphore_create(0);
    __block HvObject *producer = nil, *viewer = nil;
    dispatch_sync(r->worker, ^{
        producer = [r object:1 task:1];
        assert(producer->object && producer->paired_view);
        id<MTLCommandBuffer> cb = [r->queue commandBuffer];
        MTLRenderPassDescriptor *p = [MTLRenderPassDescriptor new];
        p.colorAttachments[0].texture = producer->object;
        p.colorAttachments[0].loadAction = MTLLoadActionClear;
        p.colorAttachments[0].storeAction = MTLStoreActionStore;
        p.colorAttachments[0].clearColor = MTLClearColorMake(1, 0, 0, 0.5);
        [[cb renderCommandEncoderWithDescriptor:p] endEncoding];
        NSMutableArray *stores = nil;
        queue_planes(producer, YES, &stores);
        assert(stores.count == 2);
        [cb addCompletedHandler:^(id<MTLCommandBuffer> finished) {
            assert(!finished.error);
            assert(!dispatch_semaphore_wait(gate, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_SEC)));
        }];
        [r commit:cb channel:0 stamp:0 complete:NO readback:stores];
        [r retireSurface:1];
        if (reopen) {
            viewer = [r object:3 task:2];
            assert(viewer && viewer->object);
        }
        assert(producer->surface->planes->dirty == 3);
        dispatch_semaphore_signal(gate);
    });
    assert(!dispatch_group_wait(r->completions, dispatch_time(DISPATCH_TIME_NOW, 15 * NSEC_PER_SEC)));
    dispatch_sync(r->worker, ^{
        assert(!r->failed);
        if (!reopen) {
            assert(!r->planar.count);
            puts("WebKit handoff: unclaimed backing released after completion");
            return;
        }
        assert(r->planar.count == 1);
        IOSurfaceRef io = viewer->surface->iosurface;
        assert(io && IOSurfaceLock(io,kIOSurfaceLockReadOnly,NULL)==KERN_SUCCESS);
        unsigned a = *(uint8_t *)IOSurfaceGetBaseAddressOfPlane(io,1);
        IOSurfaceUnlock(io,kIOSurfaceLockReadOnly,NULL);
        unsigned g = ram[2*span + 34*span];
        fprintf(stderr,"XR handoff: shared=%d, guest alpha=%u, consumer alpha=%u\n",
                viewer->surface->planes == producer->surface->planes, g, a);
        assert(viewer->surface->planes == producer->surface->planes && g == 128 && a == 128);
        sample_pair(r, viewer->object);
        [r retireSurface:2];
        assert(!r->planar.count);
    });
    if (reopen) puts("WebKit handoff: remap before completion retained colour and opacity");
}

int main(void) {
    vm_address_t base = 0;
    assert(vm_allocate(mach_task_self(), &base, ramBytes, VM_FLAGS_ANYWHERE) == KERN_SUCCESS);
    ram = (uint8_t *)base;
    @autoreleasepool { handoff(YES); }
    completed = 0;
    @autoreleasepool { handoff(NO); }
    assert(vm_deallocate(mach_task_self(), base, ramBytes) == KERN_SUCCESS);
    return 0;
}

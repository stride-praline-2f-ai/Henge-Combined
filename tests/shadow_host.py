"""Use the guest's QuartzCore workload, but send the dispatch through Combined on the host."""
from pathlib import Path
source = Path("tests/test_pvg_guest_shadow_blur.m").read_text()
bind = "    [enc setComputePipelineState:pipeline];"
assert source.count(bind) == 1
source = '#import "pvg_metal.m"\n' + source.replace(bind, '''
    HvReplay *replay = [HvReplay new];
    replay->device = device;
    replay->complaints = [NSMutableSet set];
    replay->bound_compute = [HvObject new];
    replay->bound_compute->object = pipeline;
    replay->bound_compute->compute_descriptor = [MTLComputePipelineDescriptor new];
    replay->bound_compute->compute_descriptor.computeFunction = kernelFunction;
    double start = now_seconds();
    if (![replay prepareComputeGroup:MTLSizeMake(32,32,1) encoder:enc]) {
        [enc endEncoding];
        NSLog(@"No compatible state for %d taps", taps);
        return 1;
    }
    printf("taps=%d base=%lu selected=%lu selection_us=%.1f\\n", taps,
           (unsigned long)pipeline.maxTotalThreadsPerThreadgroup,
           (unsigned long)replay->active_compute.maxTotalThreadsPerThreadgroup, (now_seconds()-start)*1e6);''')
source = source.replace('int taps, BOOL horizontal)', 'id<MTLFunction> kernelFunction, int taps, BOOL horizontal)').replace('verify(d, q, state, n.intValue','verify(d, q, state, f, n.intValue')
Path("build/shadow_host.m").write_text(source)

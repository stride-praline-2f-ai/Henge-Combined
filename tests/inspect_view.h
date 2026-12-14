static void inspect_view(HvReplay *r, HvObject *o, uint8_t *cpu) {
    id<MTLTexture> t = o->object;
    NSUInteger pitch = (t.width + 255) & ~255UL;
    id<MTLBuffer> out = [r->device newBufferWithLength:pitch*t.height options:MTLResourceStorageModeShared];
    id<MTLCommandBuffer> cb = [r->queue commandBuffer];
    id<MTLBlitCommandEncoder> blit = [cb blitCommandEncoder];
    [blit copyFromTexture:t sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(t.width,t.height,1)
             toBuffer:out destinationOffset:0 destinationBytesPerRow:pitch destinationBytesPerImage:pitch*t.height];
    [blit endEncoding];
    [cb commit];
    [cb waitUntilCompleted];
    assert(cb.status==MTLCommandBufferStatusCompleted);
    uint8_t *data=out.contents;
    IOSurfaceRef io = o->surface->iosurface;
    assert(io && !IOSurfaceLock(io,kIOSurfaceLockReadOnly,NULL));
    uint8_t *host=IOSurfaceGetBaseAddressOfPlane(io,1);
    uint8_t *guest=o->surface->mapped+o->surface->first+o->surface->plane_from[1];
    fprintf(stderr,"DIAG read bytes [12,13] guest %d %d host %d %d cpu %d %d GPU %d %d plane %lu pitch %lu\n",guest[12],guest[13],host[12],host[13],cpu[12],cpu[13],data[12],data[13],(unsigned long)t.iosurfacePlane,(unsigned long)pitch);
    IOSurfaceUnlock(io,kIOSurfaceLockReadOnly,NULL);
}

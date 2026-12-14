#import <Metal/Metal.h>
#import <Foundation/Foundation.h>
#import <IOSurface/IOSurface.h>
#include <assert.h>
enum { side=352, row=1536, alphaRow=512, alphaAt=0x88000, total=0x200000 };
int main(int argc, char **argv) { @autoreleasepool {
    assert(argc==3);
    MTLPixelFormat fmt=(MTLPixelFormat)atoi(argv[1]);
    int host=atoi(argv[2]);
    id<MTLDevice> dev=MTLCreateSystemDefaultDevice();
    assert(dev);
    printf("device %s XR=%lu XR_sRGB=%lu BGRA_XR=%lu format=%lu backing=%s\n",dev.name.UTF8String,
        (unsigned long)MTLPixelFormatBGR10_XR,(unsigned long)MTLPixelFormatBGR10_XR_sRGB,
        (unsigned long)MTLPixelFormatBGRA10_XR,(unsigned long)fmt,host?"IOSurface":"linear");
    MTLTextureDescriptor *d=[MTLTextureDescriptor texture2DDescriptorWithPixelFormat:fmt width:side height:side mipmapped:NO];
    d.storageMode=MTLStorageModeShared;
    d.usage=MTLTextureUsageRenderTarget|MTLTextureUsageShaderRead;
    id<MTLTexture> t=nil;
    id<MTLBuffer> b=nil;
    uint8_t *p=NULL;
    IOSurfaceRef s=NULL;
    if (host) {
        NSMutableArray *planes=[NSMutableArray new];
        for (int i=0;i<2;i++) {
            [planes addObject:@{(__bridge id)kIOSurfacePlaneWidth:@(side),(__bridge id)kIOSurfacePlaneHeight:@(side),
            (__bridge id)kIOSurfacePlaneOffset:@(i?alphaAt:0),(__bridge id)kIOSurfacePlaneSize:@(side*(i?alphaRow:row)),
            (__bridge id)kIOSurfacePlaneBytesPerRow:@(i?alphaRow:row),(__bridge id)kIOSurfacePlaneBytesPerElement:@(i?1:4),
            (__bridge id)kIOSurfacePlaneElementWidth:@1,(__bridge id)kIOSurfacePlaneElementHeight:@1}];
        }
        NSDictionary *props=@{(__bridge id)kIOSurfaceWidth:@(side),(__bridge id)kIOSurfaceHeight:@(side),(__bridge id)kIOSurfacePlaneInfo:planes,
                (__bridge id)kIOSurfaceAllocSize:@(total),(__bridge id)kIOSurfacePixelFormat:@('b3a8')};
        s=IOSurfaceCreate((__bridge CFDictionaryRef)props);
        assert(s && IOSurfaceGetAllocSize(s)>=total);
        assert(!IOSurfaceLock(s,0,NULL));
        p=IOSurfaceGetBaseAddress(s);
        memset(p,0x69,total);
        IOSurfaceUnlock(s,0,NULL);
        t=[dev newTextureWithDescriptor:d iosurface:s plane:0];
    } else {
        b=[dev newBufferWithLength:total options:MTLResourceStorageModeShared];
        p=b.contents;
        memset(p,0x69,total);
        t=[b newTextureWithDescriptor:d offset:0 bytesPerRow:row];
    }
    NSLog(@"probe %@",t);
    if (!t) { puts("format unavailable for this backing"); return 0; }
    id<MTLCommandQueue> q=[dev newCommandQueue];
    id<MTLCommandBuffer> cb=[q commandBuffer];
    MTLRenderPassDescriptor *pass=[MTLRenderPassDescriptor new];
    pass.colorAttachments[0].texture=t;
    pass.colorAttachments[0].loadAction=MTLLoadActionClear;
    pass.colorAttachments[0].storeAction=MTLStoreActionStore;
    pass.colorAttachments[0].clearColor=MTLClearColorMake(1,0,0,0.5);
    [[cb renderCommandEncoderWithDescriptor:pass] endEncoding];
    [cb commit]; [cb waitUntilCompleted];
    if (cb.error) NSLog(@"%@",cb.error);
    assert(cb.status==MTLCommandBufferStatusCompleted);
    if (s) assert(!IOSurfaceLock(s,kIOSurfaceLockReadOnly,NULL));
    int last=-1,changed=0;
    for(int i=0;i<total;i++) if(p[i]!=0x69){ last=i;changed++; }
    printf("probe fmt=%lu host=%d words %08x %08x %08x padding=%02x row2=%08x last=%d changed=%d alpha=%02x\n",
       (unsigned long)fmt,host,*(uint32_t*)p,*(uint32_t*)(p+4),*(uint32_t*)(p+8),p[side*4],*(uint32_t*)(p+row),last,changed,p[alphaAt]);
    if(s){IOSurfaceUnlock(s,kIOSurfaceLockReadOnly,NULL);CFRelease(s);}
    return 0;
}}

#import <AppKit/AppKit.h>
#import <WebKit/WebKit.h>
#include <assert.h>

static BOOL ready(BOOL (^predicate)(void), NSTimeInterval seconds) {
    NSDate *until = [NSDate dateWithTimeIntervalSinceNow:seconds];
    while (!predicate() && [until timeIntervalSinceNow] > 0) {
        @autoreleasepool {
            [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.025]];
        }
    }
    return predicate();
}

static NSData *picture(WKWebView *view, NSString *name) {
    __block NSImage *image;
    __block BOOL done = NO;
    WKSnapshotConfiguration *cfg = [WKSnapshotConfiguration new];
    cfg.rect = view.bounds;
    cfg.snapshotWidth = @(PAGE_W);
    [view takeSnapshotWithConfiguration:cfg completionHandler:^(NSImage *frame, NSError *error) {
        if (error) NSLog(@"snapshot failed %@",error);
        image = frame;
        done = YES;
    }];
    assert(ready(^BOOL{ return done; }, 20) && image);
    CGImageRef source = [image CGImageForProposedRect:NULL context:nil hints:nil];
    assert(source);
    NSMutableData *bytes = [NSMutableData dataWithLength:PAGE_W*PAGE_H*4];
    CGColorSpaceRef cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef ctx = CGBitmapContextCreate(bytes.mutableBytes, PAGE_W, PAGE_H, 8, PAGE_W*4, cs,
        kCGBitmapByteOrder32Big | kCGImageAlphaPremultipliedLast);
    assert(ctx);
    CGContextDrawImage(ctx, CGRectMake(0,0,PAGE_W,PAGE_H),source);
    CGContextRelease(ctx);
    CGColorSpaceRelease(cs);
    const uint8_t *p = bytes.bytes;
    unsigned ink = 0, light = 0, saturated = 0;
    for (unsigned i=0; i<PAGE_W*PAGE_H; ++i,p+=4) {
        assert(p[3] == 255);
        ink += p[0]<65 && p[1]<65 && p[2]<65;
        light += p[0]>230 && p[1]>230 && p[2]>230;
        saturated += abs((int)p[0]-p[2])>90;
    }
    printf("Hosted WebKit %s: %u dark, %u light, %u coloured pixels\n", name.UTF8String,ink,light,saturated);
    assert(ink > 450 && light > 10000 && saturated > 4000);
    assert([bytes writeToFile:[name stringByAppendingString:@".rgba"] atomically:YES]);
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithCGImage:source];
    NSData *png = [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
    assert([png writeToFile:[name stringByAppendingString:@".png"] atomically:YES]);
    return bytes;
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
        NSRect rect = NSMakeRect(0,0,PAGE_W,PAGE_H);
        NSWindow *window = [[NSWindow alloc] initWithContentRect:rect styleMask:NSWindowStyleMaskBorderless
            backing:NSBackingStoreBuffered defer:NO];
        WKWebView *web = [[WKWebView alloc] initWithFrame:rect configuration:[WKWebViewConfiguration new]];
        window.contentView = web;
        web.frame = rect;
        [window orderFrontRegardless];
        NSString *html = @"<!doctype html><meta charset=utf-8><style>"
            "body{margin:0;background:white;color:#141414;font:17px -apple-system,sans-serif}"
            "section{box-sizing:border-box;height:100vh;padding:5vw}h1{font-size:4vw}p{font-size:2vw}"
            "svg{display:block;border-radius:12px}</style>"
            "<section><h1>WebKit page one</h1>"
            "<svg viewBox='0 0 312 120'><rect width='312' height='120' fill='#1472ff'/>"
            "<circle cx='79' cy='60' r='38' fill='#ffbd41'/></svg>"
            "<p>Text, a blue rectangle and a gold circle.</p></section>"
            "<section><h1>After scrolling</h1>"
            "<svg viewBox='0 0 312 120'><rect width='312' height='120' fill='#eb2536'/>"
            "<path d='M164 100L220 10L278 100Z' fill='#feeeab'/></svg>"
            "<p>Text, a red rectangle and a triangle.</p></section>"
            "<script>document.title='loaded'</script>";
        [web loadHTMLString:html baseURL:nil];
        assert(ready(^BOOL{ return !web.loading && [web.title isEqualToString:@"loaded"]; }, 30));
        NSData *a = picture(web,@"before");
        [web evaluateJavaScript:@"scrollTo(0,innerHeight);document.title=scrollY===innerHeight?'scrolled':'failed'" completionHandler:nil];
        assert(ready(^BOOL{ return [web.title isEqualToString:@"scrolled"]; }, 10));
        NSData *b = picture(web,@"after");
        assert(![a isEqualToData:b]);
        puts("Hosted WebKit: HTML, CSS, JavaScript, SVG and scroll passed");
    }
}

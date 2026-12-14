#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>

// Only guest output is forwarded. The consumer releases the frame's slot
// after the bounded network send (or immediately if the link was closed).
void hr_begin(int edge, int fps, BOOL sound, void (^sink)(NSData *, void (^)(void)));
void hr_end(void);
void hr_rate(int fps);
BOOL hr_needs_redraw(void);
NSData *hr_audio(void);
@interface HRDecoder : NSObject
- (CMSampleBufferRef)decodePacket:(NSData *)packet CF_RETURNS_RETAINED NS_SWIFT_NAME(decode(_:));
@end

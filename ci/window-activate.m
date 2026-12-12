/* The command-line test runner receives no Finder reopen event.
   Exercise the loaded SwiftUI app's standard File > New Window command
   if launching did not bring up an initial window. macOS test host only. */
#import <AppKit/AppKit.h>
void test_host_show_window(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        NSApplication *app = NSApp;
        fprintf(stderr, "Window host: %ld windows, policy %ld, active %d, bundle %s\\n",
                (long)app.windows.count, (long)app.activationPolicy, app.active,
                NSBundle.mainBundle.bundleIdentifier.UTF8String);
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        [app activateIgnoringOtherApps:YES];
        for (NSWindow *window in app.windows) {
            if (window.isVisible && window.canBecomeMainWindow) return;
        }
        for (NSMenuItem *group in app.mainMenu.itemArray) {
            NSMenu *menu = group.submenu;
            for (NSMenuItem *item in menu.itemArray) {
                if ([item.keyEquivalent isEqualToString:@"n"] && item.enabled) {
                    fprintf(stderr, "Window host: invoking %s\\n", item.title.UTF8String);
                    [menu performActionForItemAtIndex:[menu indexOfItem:item]];
                    return;
                }
            }
        }
    });
}

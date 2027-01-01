#import "Driver.h"
#import "../../../native_ui_appkit/src/progress.h"

extern double measurePage(int operation, double width, double level);
extern NSView *displayPage(void);
extern void setMeterClass(Class type);

@interface Canvas : NSView
@end
@implementation Canvas
- (BOOL)isFlipped { return YES; }
@end

static NSView *canvas;
static void change(int phase, int i) {
  if (i < 0) {
    measurePage(0, phase == 1 ? 620 : 1032, .25);
    showPage(canvas, displayPage(), phase == 1);
  } else if (phase == 0) {
    int t = 64 - abs(i % 128 - 64);
    measurePage(5, 1032 + 4 * t, .25 + t / 128.);
  } else if (phase == 1) {
    movePage(4 * (118 - abs(i % 236 - 118)));
  } else {
    measurePage(4, 1032, i % 2 ? .25 : .75);
  }
}

int main(void) {
  @autoreleasepool {
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 1288, 500)
        styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    if ([NSProcessInfo.processInfo.environment[@"EVAL_IMPL"] isEqual:@"appkit-instant"]) {
      setMeterClass(NUIProgressBar.class);
    }
    canvas = [Canvas new];
    window.contentView = canvas;
    runDisplay(canvas, change);
    [NSApp run];
  }
}

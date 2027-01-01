#import <AppKit/AppKit.h>

// A negative index mounts a phase. Other indices are elapsed 120 Hz slots
// (animation/scroll) or the sequence number of a dispatched key (input).
typedef void (*DisplayStep)(int phase, int index);
void runDisplay(NSView *container, DisplayStep step);
void showPage(NSView *container, NSView *page, bool scroll);
void movePage(double offset);

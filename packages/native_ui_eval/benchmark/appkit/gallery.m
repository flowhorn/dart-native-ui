#import <AppKit/AppKit.h>
#import <time.h>

// Direct AppKit counterpart to RetainedPage. Keep layout and control writes
// entirely inside the Objective-C timer. Both sides use the same verifier.
@interface PageBox : NSView
@end
@implementation PageBox
- (BOOL)isFlipped { return YES; }
@end

static NSView *page;
static NSSlider *balance;
static NSProgressIndicator *meter;
static Class meterClass;
void setMeterClass(Class type) { meterClass = type; }
static NSTextField *status;

static NSString *statusText(bool high) {
  return high ? @"Monitor balance · 75%" : @"Balance · 25%";
}

static NSView *box(NSView *parent) {
  NSView *child = [PageBox new];
  [parent addSubview:child];
  return child;
}

static NSTextField *label(NSView *parent, NSString *text, double size) {
  NSTextField *field = [NSTextField labelWithString:text];
  field.font = [NSFont systemFontOfSize:size];
  [parent addSubview:field];
  return field;
}

static void buildPage(void) {
  page = [PageBox new];
  label(page, @"Controls", 22);
  NSView *body = box(page);
  NSArray *captions = @[@"Enabled", @"Mute", @"Volume", @"Level", @"Balance", @"Meter"];
  for (NSString *name in @[@"Output", @"Monitor"]) {
    NSView *panel = box(body);
    label(panel, name, 18);
    for (int i = 0; i < 6; i++) {
      NSView *row = box(panel);
      label(row, captions[i], 14);
      if (i == 0) {
        NSSwitch *toggle = [NSSwitch new];
        toggle.state = NSControlStateValueOn;
        [row addSubview:toggle];
      } else if (i == 1) {
        [row addSubview:[NSButton checkboxWithTitle:@"" target:nil action:NULL]];
      } else if (i % 2 == 0) {
        balance = [NSSlider new];
        balance.minValue = 0;
        balance.maxValue = 1;
        balance.continuous = YES;
        balance.doubleValue = 0.25;
        [row addSubview:balance];
      } else {
        meter = [(meterClass ?: NSProgressIndicator.class) new];
        meter.style = NSProgressIndicatorStyleBar;
        meter.indeterminate = NO;
        meter.displayedWhenStopped = YES;
        meter.minValue = 0;
        meter.maxValue = 1;
        meter.doubleValue = 0.25;
        [row addSubview:meter];
      }
    }
  }
  status = label(box(page), statusText(false), 14);
}

static NSRect statusRect(NSTextField *field) {
  return NSMakeRect(0, 0, ceil(field.intrinsicContentSize.width), 32);
}

static const double heights[] = {34, 28, 36, 8, 36, 8};

// In check mode this visits the rendered NSViews without writing any frames.
static bool place(NSView *view, NSRect frame, bool check) {
  if (check) return NSEqualRects(view.frame, frame);
  view.frame = frame;
  return true;
}

static bool layoutPage(NSView *root, double width, bool check) {
  bool stacked = width < 840;
  double inner = width - 48;
  double panelWidth = stacked ? inner : (inner - 24) / 2;
  double bodyHeight = stacked ? 720 : 348;
  double rowWidth = panelWidth - 32;
  double caption = rowWidth / 4;
  NSView *body = root.subviews[1];
  NSView *footer = root.subviews[2];
  if (!place(root, NSMakeRect(0, 0, width, bodyHeight + 152), check) ||
      !place(root.subviews[0], NSMakeRect(24, 24, inner, 40), check) ||
      !place(body, NSMakeRect(24, 80, inner, bodyHeight), check)) return false;
  for (int p = 0; p < 2; p++) {
    NSView *panel = body.subviews[p];
    if (!place(panel, NSMakeRect(stacked ? 0 : p * (panelWidth + 24),
                                 stacked ? p * 372 : 0, panelWidth, 348), check) ||
        !place(panel.subviews[0], NSMakeRect(16, 16, rowWidth, 28), check)) return false;
    for (int i = 0; i < 6; i++) {
      NSView *row = panel.subviews[i+1];
      double w = i == 0 ? 54 : i == 1 ? 28 : rowWidth - caption - 12;
      if (!place(row, NSMakeRect(16, 52 + i * 48, rowWidth, 40), check) ||
          !place(row.subviews[0], NSMakeRect(0, 8, caption, 24), check) ||
          !place(row.subviews[1], NSMakeRect(caption + 12, (40 - heights[i])/2, w, heights[i]), check)) return false;
    }
  }
  NSTextField *field = (NSTextField *)footer.subviews.firstObject;
  return place(footer, NSMakeRect(24, 96 + bodyHeight, inner, 32), check) &&
         place(field, statusRect(field), check);
}

double measurePage(int operation, double width, double level) {
  @autoreleasepool {
    uint64_t start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    if (operation == 0) buildPage();
    if (operation <= 2 || operation == 5) {
      layoutPage(page, width, false);
    }
    if (operation >= 3) {
      balance.doubleValue = meter.doubleValue = level;
      if (operation == 4) {
        status.stringValue = statusText(level == 0.75);
        status.frame = statusRect(status);
      }
    }
    return (clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - start) / 1000.0;
  }
}

bool verifyPage(void *handle, double width, double level, bool changed) {
  @autoreleasepool {
    NSView *root = handle ? (__bridge NSView *)handle : page;
    if (root.subviews.count != 3 || root.subviews[1].subviews.count != 2 ||
        root.subviews[2].subviews.count != 1) return false;
    for (int p = 0; p < 2; p++) {
      NSView *panel = root.subviews[1].subviews[p];
      if (panel.subviews.count != 7) return false;
      for (int i = 0; i < 6; i++) {
        NSView *row = panel.subviews[i+1];
        if (row.subviews.count != 2) return false;
        id control = row.subviews[1];
        if (i == 0 && (![control isKindOfClass:NSSwitch.class] || [(NSSwitch *)control state] != NSControlStateValueOn)) return false;
        if (i == 1 && (![control isKindOfClass:NSButton.class] || [(NSButton *)control state] != NSControlStateValueOff)) return false;
        if (i >= 2 && (![control isKindOfClass:i % 2 ? NSProgressIndicator.class : NSSlider.class] ||
            [control doubleValue] != (p == 1 && i >= 4 ? level : 0.25))) return false;
      }
    }
    NSTextField *field = (NSTextField *)root.subviews[2].subviews[0];
    return [field.stringValue isEqualToString:statusText(changed)] && layoutPage(root, width, true);
  }
}

void clearPage(void) {
  status = nil;
  balance = nil;
  meter = nil;
  page = nil;
}

// Exercise normal AppKit target/action dispatch on both sides. The slider
// position is already set when the timer starts, as it would be in a drag.
@interface FeedbackTarget : NSObject
@property(nonatomic, strong) NSProgressIndicator *progress;
- (void)changed:(NSSlider *)sender;
@end
@implementation FeedbackTarget
- (void)changed:(NSSlider *)sender {
  self.progress.doubleValue = sender.doubleValue;
}
@end

static FeedbackTarget *feedback;
static NSSlider *source;

void prepareFeedback(void) {
  feedback = [FeedbackTarget new];
  feedback.progress = [NSProgressIndicator new];
  feedback.progress.indeterminate = NO;
  feedback.progress.maxValue = 1;
  feedback.progress.doubleValue = 0.25;
  source = [NSSlider sliderWithValue:0.25 minValue:0 maxValue:1 target:feedback
                             action:@selector(changed:)];
}

double measureFeedback(void *sliderHandle, void *progressHandle, double value) {
  @autoreleasepool {
    NSSlider *slider = sliderHandle ? (__bridge NSSlider *)sliderHandle : source;
    NSProgressIndicator *progress = progressHandle ?
        (__bridge NSProgressIndicator *)progressHandle : feedback.progress;
    slider.doubleValue = value;
    if (progress.doubleValue == value) return -1;
    uint64_t start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    BOOL sent = [slider sendAction:slider.action to:slider.target];
    uint64_t elapsed = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - start;
    if (!sent || progress.doubleValue != value) return -1;
    return elapsed / 1000.0;
  }
}

void clearFeedback(void) {
  source = nil;
  feedback = nil;
}

// A real AppKit clip view scrolls the already-laid-out page. All three
// AppKit variants share this host and the same timer boundary.
static NSScrollView *viewport;
static NSWindow *scrollWindow;

void attachScroller(void *handle, double height) {
  NSView *root = handle ? (__bridge NSView *)handle : page;
  viewport = [[NSScrollView alloc] initWithFrame:NSMakeRect(0, 0, root.frame.size.width, height)];
  viewport.borderType = NSNoBorder;
  viewport.drawsBackground = NO;
  scrollWindow = [[NSWindow alloc] initWithContentRect:viewport.frame
                                             styleMask:NSWindowStyleMaskBorderless
                                               backing:NSBackingStoreBuffered defer:NO];
  scrollWindow.contentView = viewport;
  viewport.documentView = root;
  [viewport layoutSubtreeIfNeeded];
}

double scrollPage(double y) {
  @autoreleasepool {
    NSClipView *clip = viewport.contentView;
    if (!clip || clip.bounds.origin.y == y) return -1;
    uint64_t start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    [clip scrollToPoint:NSMakePoint(0, y)];
    [viewport reflectScrolledClipView:clip];
    [viewport layoutSubtreeIfNeeded];
    double us = (clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - start) / 1000.0;
    NSRect visible = viewport.documentVisibleRect;
    if (visible.origin.y != y || visible.size.height != viewport.frame.size.height) return -1;
    return us;
  }
}

void detachScroller(void) {
  viewport.documentView = nil;
  scrollWindow = nil;
  viewport = nil;
}

NSView *displayPage(void) { return page; }

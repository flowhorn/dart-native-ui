#import <AppKit/AppKit.h>
#import <time.h>

// Direct AppKit on the same main thread as the Zero fixture. Keep the timer
// inside Objective-C so the benchmark harness's FFI call is outside the sample.
@interface Column : NSView
@end
@implementation Column
- (BOOL)isFlipped { return YES; }
@end

static Column *root;

static NSString *title(int index) {
  return [NSString stringWithFormat:@"Row %d", index];
}

bool columnTextMatches(void *view, int count, bool changed) {
  @autoreleasepool {
    NSTextField *label = (__bridge NSTextField *)view;
    return [label.stringValue isEqualToString:changed ? @"Changed" : title(count - 1)];
  }
}

bool columnFramesMatch(void *view, int count, double width, double rowHeight) {
  NSView *column = (__bridge NSView *)view;
  if (column.subviews.count != count ||
      !NSEqualRects(column.frame, NSMakeRect(0, 0, width, rowHeight * count))) return false;
  int i = 0;
  for (NSView *label in column.subviews) {
    if (!NSEqualRects(label.frame, NSMakeRect(0, rowHeight * i++, width, rowHeight))) return false;
  }
  return true;
}

static void resize(double width, double rowHeight) {
  root.frame = NSMakeRect(0, 0, width, rowHeight * root.subviews.count);
  int index = 0;
  for (NSView *label in root.subviews) {
    label.frame = NSMakeRect(0, rowHeight * index++, width, rowHeight);
  }
}

double measureColumn(int operation, int count, double width, double rowHeight,
                     double fontSize, bool changed) {
  @autoreleasepool {
    uint64_t start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    switch (operation) {
      case 0:
        root = [Column new];
        for (int i = 0; i < count; ++i) {
          NSTextField *label = [NSTextField labelWithString:title(i)];
          label.font = [NSFont systemFontOfSize:fontSize];
          [root addSubview:label];
        }
        resize(width, rowHeight);
        break;
      case 1:
        resize(width, rowHeight);
        break;
      case 2:
        ((NSTextField *)root.subviews.lastObject).stringValue = changed ? @"Changed" : title(count - 1);
        break;
      default:
        return -1;
    }
    uint64_t elapsed = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - start;
    if (operation == 1 && !columnFramesMatch((__bridge void *)root, count, width, rowHeight)) {
      return -1;
    }
    NSTextField *last = (NSTextField *)root.subviews.lastObject;
    if (root.subviews.count != count ||
        !NSEqualRects(last.frame, NSMakeRect(0, rowHeight * (count - 1), width, rowHeight)) ||
        ![last.stringValue isEqualToString:changed ? @"Changed" : title(count - 1)]) {
      return -1;
    }
    return elapsed / 1000.0;
  }
}

void clearColumn(void) {
  root = nil;
}

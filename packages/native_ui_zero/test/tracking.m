#import <AppKit/AppKit.h>

typedef void (*Completion)(int);

// Schedule after Dart has yielded to AppKit. Checking the result inside the
// native event handler distinguishes immediate callbacks from queued messages.
void runTracking(NSSlider *slider, NSProgressIndicator *bar, NSTextField *label,
                 Completion complete) {
  dispatch_async(dispatch_get_main_queue(), ^{
    __block int matched = 0;
    NSTimer *tick = [NSTimer timerWithTimeInterval:0.005 repeats:YES block:^(NSTimer *timer) {
      slider.doubleValue = matched;
      [slider sendAction:slider.action to:slider.target];
      double expected = 1 - matched / 100.0;
      if (fabs(bar.doubleValue - expected) > 0.00001 ||
          ![label.stringValue isEqual:[NSString stringWithFormat:@"Item %d", matched]]) {
        [timer invalidate];
        return;
      }
      if (++matched == 101) [timer invalidate];
    }];
    [NSRunLoop.currentRunLoop addTimer:tick forMode:NSEventTrackingRunLoopMode];
    NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow:4];
    while (tick.valid && deadline.timeIntervalSinceNow > 0) {
      [NSRunLoop.currentRunLoop runMode:NSEventTrackingRunLoopMode beforeDate:deadline];
    }
    [tick invalidate];
    complete(matched);
  });
}

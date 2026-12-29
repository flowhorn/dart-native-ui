#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>

typedef void (*Completion)(int);

// Read the presentation tree, since doubleValue is already at its target
// even while AppKit is still animating the fill. Avoid private layer names.
static bool widthsMatch(CALayer *layer) {
  CALayer *visible = layer.presentationLayer;
  if (!visible || fabs(visible.bounds.size.width - layer.bounds.size.width) > 1) {
    fprintf(stderr, "Progress width on screen %.1f, expected %.1f\n",
            visible.bounds.size.width, layer.bounds.size.width);
    return false;
  }
  for (CALayer *child in layer.sublayers) {
    if (!widthsMatch(child)) return false;
  }
  return true;
}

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
    if (matched != 101) {
      complete(matched);
      return;
    }
    // Let the last value (0%) reach the screen, then jump to 75% and
    // sample after several frames, well before a 500 ms animation ends.
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 100 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
      slider.doubleValue = 25;
      [slider sendAction:slider.action to:slider.target];
      dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 80 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        complete(bar.doubleValue == 0.75 && widthsMatch(bar.layer) ? matched : -1);
      });
    });
  });
}

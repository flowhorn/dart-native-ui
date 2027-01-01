#pragma once
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>

// AppKit adds an explicit fill animation during updateLayer, after the
// doubleValue setter returns. A zero-duration context around the setter
// cannot prevent it. Keep the native drawing and the view's own animations.
static void finishProgressAnimations(CALayer *layer) {
  for (CALayer *child in layer.sublayers) {
    [child removeAllAnimations];
    finishProgressAnimations(child);
  }
}

@interface NUIProgressBar : NSProgressIndicator
@end
@implementation NUIProgressBar
- (void)updateLayer {
  [super updateLayer];
  if (!self.indeterminate) finishProgressAnimations(self.layer);
}
@end

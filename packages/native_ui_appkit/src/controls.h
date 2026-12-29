#import <objc/runtime.h>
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

// NSControl targets are weak. Retain one target per control, and clear the
// Dart trampoline before releasing the view, even if a host retains it.
@interface NUIAction : NSObject
@property(nonatomic) Action callback;
@property(nonatomic) NUIDispatch delivery;
@property(nonatomic) BOOL pending;
@property(nonatomic, copy) NSString *symbol;
@property(nonatomic) BOOL running;
@end
@implementation NUIAction
- (void)pressed:(id)sender {
  if (_callback && !nuiInvoke(_delivery)) _callback();
}
- (void)changed:(id)sender {
  if (!_callback || nuiInvoke(_delivery)) return;
  // Only the asynchronous fallback needs to coalesce continuous edits.
  if (!_pending) {
    _pending = YES;
    _callback();
  }
}
@end

static char targetKey;
static NUIAction *targetFor(NSView *view) {
  return objc_getAssociatedObject(view, &targetKey);
}

void nui_appkit_bind(NSView *view, void *api, Action direct) {
  targetFor(view).delivery = nuiDispatch(api, direct);
}

static void nuiDisconnect(NSView *view) {
  NUIAction *target = targetFor(view);
  if (!target) return;
  target.callback = NULL;
  target.delivery = (NUIDispatch){0};
  [NSNotificationCenter.defaultCenter removeObserver:target];
  objc_setAssociatedObject(view, &targetKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

void *nui_appkit_retain_view(NSView *view) {
  if (![view isKindOfClass:NSView.class] || view.superview) return NULL;
  return (__bridge_retained void *)view;
}

static id decode(const char *json) {
  NSData *data = [NSData dataWithBytes:json length:strlen(json)];
  return [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingFragmentsAllowed error:nil];
}

void *nui_appkit_control(const char *json, Action callback) {
  NSDictionary *config = decode(json);
  NSString *kind = config[@"kind"];
  NSView *view;
  NUIAction *target = [NUIAction new];
  target.callback = callback;
  if ([kind isEqual:@"toggle"]) {
    view = [NSSwitch new];
  } else if ([kind isEqual:@"slider"]) {
    NSSlider *slider = [NSSlider new];
    slider.minValue = [config[@"min"] doubleValue];
    slider.maxValue = [config[@"max"] doubleValue];
    slider.continuous = YES;
    view = slider;
  } else if ([kind isEqual:@"stepper"]) {
    NSStepper *stepper = [NSStepper new];
    stepper.minValue = [config[@"min"] doubleValue];
    stepper.maxValue = [config[@"max"] doubleValue];
    stepper.increment = [config[@"step"] doubleValue];
    stepper.valueWraps = NO;
    view = stepper;
  } else if ([kind isEqual:@"segments"]) {
    view = [NSSegmentedControl segmentedControlWithLabels:config[@"items"]
        trackingMode:NSSegmentSwitchTrackingSelectOne target:nil action:NULL];
  } else if ([kind isEqual:@"picker"]) {
    NSPopUpButton *picker = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
    [picker addItemsWithTitles:config[@"items"]];
    view = picker;
  } else if ([kind isEqual:@"date"]) {
    NSDatePicker *picker = [NSDatePicker new];
    picker.datePickerStyle = NSDatePickerStyleTextFieldAndStepper;
    picker.datePickerElements = NSDatePickerElementFlagYearMonthDay;
    view = picker;
  } else if ([kind isEqual:@"progress"] || [kind isEqual:@"activity"]) {
    BOOL activity = [kind isEqual:@"activity"];
    NSProgressIndicator *progress = activity ? [NSProgressIndicator new] : [NUIProgressBar new];
    progress.indeterminate = activity;
    progress.style = progress.indeterminate ? NSProgressIndicatorStyleSpinning : NSProgressIndicatorStyleBar;
    progress.displayedWhenStopped = YES;
    progress.minValue = 0;
    progress.maxValue = 1;
    view = progress;
  } else if ([kind isEqual:@"symbol"]) {
    NSImageView *image = [NSImageView new];
    image.imageScaling = NSImageScaleProportionallyUpOrDown;
    image.contentTintColor = NSColor.controlAccentColor;
    view = image;
  } else if ([kind isEqual:@"text"] || [kind isEqual:@"secure"] || [kind isEqual:@"search"]) {
    NSTextField *field = [kind isEqual:@"secure"] ? [NSSecureTextField new] :
        [kind isEqual:@"search"] ? [NSSearchField new] : [NSTextField new];
    field.placeholderString = config[@"placeholder"];
    field.usesSingleLineMode = YES;
    field.bezelStyle = NSTextFieldRoundedBezel;
    [NSNotificationCenter.defaultCenter addObserver:target selector:@selector(changed:)
        name:NSControlTextDidChangeNotification object:field];
    view = field;
  } else {
    return NULL;
  }
  if ([view isKindOfClass:NSControl.class] && ![view isKindOfClass:NSTextField.class]
      && ![view isKindOfClass:NSImageView.class]) {
    NSControl *control = (NSControl *)view;
    control.target = target;
    control.action = @selector(changed:);
  }
  objc_setAssociatedObject(view, &targetKey, target, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
  return (__bridge_retained void *)view;
}

static NSSize nuiSize(NSView *view) {
  NSSize size = view.intrinsicContentSize;
  if (!targetFor(view)) return size;
  if ([view isKindOfClass:NSTextField.class]) return NSMakeSize(180, MAX(24, size.height));
  if ([view isKindOfClass:NSSlider.class]) return NSMakeSize(150, MAX(20, size.height));
  if ([view isKindOfClass:NSProgressIndicator.class]) {
    return ((NSProgressIndicator *)view).indeterminate ? NSMakeSize(20,20) : NSMakeSize(150,10);
  }
  if ([view isKindOfClass:NSImageView.class]) return NSMakeSize(24,24);
  if ([view isKindOfClass:NSControl.class]) {
    NSSize fitting = ((NSControl *)view).cell.cellSize;
    size.width = MAX(size.width, fitting.width);
    size.height = MAX(size.height, fitting.height);
  }
  return size;
}

#define IS(type) [view isKindOfClass:type.class]
#define AS(type) ((type *)view)

void nui_appkit_write(NSView *view, const char *json) {
  id value = decode(json);
  if (IS(NSTextField)) AS(NSTextField).stringValue = value;
  else if (IS(NSSwitch)) AS(NSSwitch).state = [value boolValue] ? NSControlStateValueOn : NSControlStateValueOff;
  else if (IS(NSSegmentedControl)) AS(NSSegmentedControl).selectedSegment = [value integerValue];
  else if (IS(NSPopUpButton)) [AS(NSPopUpButton) selectItemAtIndex:[value integerValue]];
  else if (IS(NSDatePicker)) AS(NSDatePicker).dateValue = [NSDate dateWithTimeIntervalSince1970:[value doubleValue]/1000];
  else if (IS(NSProgressIndicator)) {
    NSProgressIndicator *progress = AS(NSProgressIndicator);
    if (!progress.indeterminate) progress.doubleValue = [value doubleValue];
    else {
      targetFor(view).running = [value boolValue];
      if ([value boolValue]) [progress startAnimation:nil];
      else [progress stopAnimation:nil];
    }
  } else if (IS(NSImageView)) {
    targetFor(view).symbol = value;
    AS(NSImageView).image = [NSImage imageWithSystemSymbolName:value accessibilityDescription:value];
  } else AS(NSControl).doubleValue = [value doubleValue];
}

char *nui_appkit_read(NSView *view) {
  targetFor(view).pending = NO;
  id value;
  if (IS(NSTextField)) value = AS(NSTextField).stringValue;
  else if (IS(NSSwitch)) value = @(AS(NSSwitch).state == NSControlStateValueOn);
  else if (IS(NSSegmentedControl)) value = @(AS(NSSegmentedControl).selectedSegment);
  else if (IS(NSPopUpButton)) value = @(AS(NSPopUpButton).indexOfSelectedItem);
  else if (IS(NSDatePicker)) value = @(AS(NSDatePicker).dateValue.timeIntervalSince1970 * 1000);
  else if (IS(NSProgressIndicator)) value = AS(NSProgressIndicator).indeterminate
      ? @(targetFor(view).running) : @(AS(NSProgressIndicator).doubleValue);
  else if (IS(NSImageView)) value = targetFor(view).symbol;
  else value = @(AS(NSControl).doubleValue);
  NSData *data = [NSJSONSerialization dataWithJSONObject:value options:NSJSONWritingFragmentsAllowed error:nil];
  return data ? strndup(data.bytes, data.length) : NULL;
}
#undef IS
#undef AS

#import <objc/runtime.h>

@interface NUIMobileAction : NSObject <UISearchBarDelegate>
@property(nonatomic) Action callback;
@property(nonatomic, weak) UIProgressView *progress;
@property(nonatomic, weak) UILabel *percent;
@property(nonatomic) BOOL pending;
- (void)reflect:(UISlider *)slider;
@property(nonatomic, copy) NSString *symbol;
@property(nonatomic, copy) NSArray<NSString *> *items;
@property(nonatomic) NSInteger selection;
@end
@implementation NUIMobileAction
- (void)reflect:(UISlider *)slider {
  if (!_progress && !_percent) return;
  double fraction = (slider.value - slider.minimumValue) / (slider.maximumValue - slider.minimumValue);
  [_progress setProgress:fraction animated:NO];
  _percent.text = [NSString stringWithFormat:@"%.0f%%", fraction * 100];
}
- (void)changed:(id)sender {
  if ([sender isKindOfClass:UISlider.class]) [self reflect:sender];
  // Continuous tracking can outpace the isolate. A single queued callback
  // reads the latest value instead of replaying obsolete positions.
  if (_callback && !_pending) {
    _pending = YES;
    _callback();
  }
}
- (void)searchBar:(UISearchBar *)bar textDidChange:(NSString *)text {
  [self changed:bar];
}
@end

static char targetKey;
static NUIMobileAction *targetFor(UIView *view) {
  return objc_getAssociatedObject(view, &targetKey);
}

void nui_uikit_link(UISlider *slider, UIProgressView *progress, UILabel *percent) {
  NUIMobileAction *target = targetFor(slider);
  target.progress = progress;
  target.percent = percent;
  [target reflect:slider];
}

static void nuiDisconnect(UIView *view) {
  NUIMobileAction *target = targetFor(view);
  if (!target) return;
  target.callback = NULL;
  if ([view isKindOfClass:UIControl.class]) {
    [(UIControl *)view removeTarget:target action:NULL forControlEvents:UIControlEventAllEvents];
  }
  objc_setAssociatedObject(view, &targetKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

void *nui_uikit_retain_view(UIView *view) {
  if (![view isKindOfClass:UIView.class] || view.superview) return NULL;
  return (__bridge_retained void *)view;
}

static id decode(const char *json) {
  NSData *data = [NSData dataWithBytes:json length:strlen(json)];
  return [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingFragmentsAllowed error:nil];
}

static void selectItem(UIButton *button, NSInteger index) {
  NUIMobileAction *target = targetFor(button);
  target.selection = index;
  [button setTitle:target.items[index] forState:UIControlStateNormal];
  if (@available(iOS 14.0, *)) {
    NSMutableArray *actions = [NSMutableArray array];
    __weak UIButton *weakButton = button;
    [target.items enumerateObjectsUsingBlock:^(NSString *name, NSUInteger i, BOOL *stop) {
      UIAction *action = [UIAction actionWithTitle:name image:nil identifier:nil handler:^(UIAction *sender) {
        UIButton *current = weakButton;
        if (!current || !targetFor(current)) return;
        selectItem(current, i);
        [targetFor(current) changed:current];
      }];
      action.state = i == index ? UIMenuElementStateOn : UIMenuElementStateOff;
      [actions addObject:action];
    }];
    button.menu = [UIMenu menuWithChildren:actions];
    button.showsMenuAsPrimaryAction = YES;
  }
}

void *nui_uikit_control(const char *json, Action callback) {
  NSDictionary *config = decode(json);
  NSString *kind = config[@"kind"];
  NUIMobileAction *target = [NUIMobileAction new];
  target.callback = callback;
  UIView *view;
  UIControlEvents events = UIControlEventValueChanged;
  if ([kind isEqual:@"toggle"]) {
    view = [UISwitch new];
  } else if ([kind isEqual:@"slider"]) {
    UISlider *slider = [UISlider new];
    slider.minimumValue = [config[@"min"] floatValue];
    slider.maximumValue = [config[@"max"] floatValue];
    view = slider;
  } else if ([kind isEqual:@"stepper"]) {
    UIStepper *stepper = [UIStepper new];
    stepper.minimumValue = [config[@"min"] doubleValue];
    stepper.maximumValue = [config[@"max"] doubleValue];
    stepper.stepValue = [config[@"step"] doubleValue];
    view = stepper;
  } else if ([kind isEqual:@"segments"]) {
    view = [[UISegmentedControl alloc] initWithItems:config[@"items"]];
  } else if ([kind isEqual:@"picker"]) {
    if (@available(iOS 14.0, *)) {
      target.items = config[@"items"];
      view = [UIButton buttonWithType:UIButtonTypeSystem];
    } else return NULL;
  } else if ([kind isEqual:@"date"]) {
    UIDatePicker *picker = [UIDatePicker new];
    picker.datePickerMode = UIDatePickerModeDate;
    if (@available(iOS 14.0, *)) picker.preferredDatePickerStyle = UIDatePickerStyleCompact;
    view = picker;
  } else if ([kind isEqual:@"progress"]) {
    view = [UIProgressView new];
  } else if ([kind isEqual:@"activity"]) {
    UIActivityIndicatorView *spinner = [UIActivityIndicatorView new];
    spinner.hidesWhenStopped = NO;
    view = spinner;
  } else if ([kind isEqual:@"symbol"]) {
    UIImageView *image = [UIImageView new];
    image.contentMode = UIViewContentModeScaleAspectFit;
    view = image;
  } else if ([kind isEqual:@"search"]) {
    UISearchBar *search = [UISearchBar new];
    search.placeholder = config[@"placeholder"];
    search.searchBarStyle = UISearchBarStyleMinimal;
    search.delegate = target;
    view = search;
  } else if ([kind isEqual:@"text"] || [kind isEqual:@"secure"]) {
    UITextField *field = [UITextField new];
    field.placeholder = config[@"placeholder"];
    field.secureTextEntry = [kind isEqual:@"secure"];
    field.borderStyle = UITextBorderStyleRoundedRect;
    events = UIControlEventEditingChanged;
    view = field;
  } else return NULL;
  if ([view isKindOfClass:UIControl.class]) {
    [(UIControl *)view addTarget:target action:@selector(changed:) forControlEvents:events];
  }
  objc_setAssociatedObject(view, &targetKey, target, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
  return (__bridge_retained void *)view;
}

#define IS(type) [view isKindOfClass:type.class]
#define AS(type) ((type *)view)

static CGSize nuiSize(UIView *view) {
  CGSize size = view.intrinsicContentSize;
  if (!targetFor(view)) return size;
  if (IS(UITextField)) return CGSizeMake(180, MAX(34, size.height));
  if (IS(UISearchBar)) return CGSizeMake(200, 52);
  if (IS(UISlider)) return CGSizeMake(150, MAX(31, size.height));
  if (IS(UIProgressView)) return CGSizeMake(150, MAX(4, size.height));
  if (IS(UIImageView)) return CGSizeMake(24, 24);
  if (IS(UIButton)) {
    for (NSString *title in targetFor(view).items) {
      CGSize text = [title sizeWithAttributes:@{NSFontAttributeName: AS(UIButton).titleLabel.font}];
      size.width = MAX(size.width, text.width + 16);
    }
  }
  if (size.width <= 0 || size.height <= 0) size = [view sizeThatFits:CGSizeMake(320, 100)];
  return size;
}

void nui_uikit_write(UIView *view, const char *json) {
  id value = decode(json);
  if (IS(UITextField)) AS(UITextField).text = value;
  else if (IS(UISearchBar)) AS(UISearchBar).text = value;
  else if (IS(UISwitch)) AS(UISwitch).on = [value boolValue];
  else if (IS(UISegmentedControl)) AS(UISegmentedControl).selectedSegmentIndex = [value integerValue];
  else if (IS(UIButton)) selectItem(AS(UIButton), [value integerValue]);
  else if (IS(UIDatePicker)) AS(UIDatePicker).date = [NSDate dateWithTimeIntervalSince1970:[value doubleValue]/1000];
  else if (IS(UIStepper)) AS(UIStepper).value = [value doubleValue];
  else if (IS(UISlider)) AS(UISlider).value = [value floatValue];
  else if (IS(UIProgressView)) AS(UIProgressView).progress = [value floatValue];
  else if (IS(UIImageView)) {
    targetFor(view).symbol = value;
    AS(UIImageView).image = [UIImage systemImageNamed:value];
  } else if (IS(UIActivityIndicatorView)) {
    if ([value boolValue]) [AS(UIActivityIndicatorView) startAnimating];
    else [AS(UIActivityIndicatorView) stopAnimating];
  }
  if (IS(UISlider)) [targetFor(view) reflect:AS(UISlider)];
}

char *nui_uikit_read(UIView *view) {
  targetFor(view).pending = NO;
  id value;
  if (IS(UITextField)) value = AS(UITextField).text ?: @"";
  else if (IS(UISearchBar)) value = AS(UISearchBar).text ?: @"";
  else if (IS(UISwitch)) value = @(AS(UISwitch).on);
  else if (IS(UISegmentedControl)) value = @(AS(UISegmentedControl).selectedSegmentIndex);
  else if (IS(UIButton)) value = @(targetFor(view).selection);
  else if (IS(UIDatePicker)) value = @(AS(UIDatePicker).date.timeIntervalSince1970 * 1000);
  else if (IS(UIStepper)) value = @(AS(UIStepper).value);
  else if (IS(UISlider)) value = @(AS(UISlider).value);
  else if (IS(UIProgressView)) value = @(AS(UIProgressView).progress);
  else if (IS(UIImageView)) value = targetFor(view).symbol;
  else if (IS(UIActivityIndicatorView)) value = @(AS(UIActivityIndicatorView).isAnimating);
  else return NULL;
  NSData *data = [NSJSONSerialization dataWithJSONObject:value options:NSJSONWritingFragmentsAllowed error:nil];
  return data ? strndup(data.bytes, data.length) : NULL;
}
#undef IS
#undef AS

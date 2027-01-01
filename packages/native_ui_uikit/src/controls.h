#import <objc/runtime.h>
#import "nui_values.h"

@interface NUIMobileAction : NSObject <UISearchBarDelegate, UITextViewDelegate, UITextFieldDelegate, UITabBarDelegate, UITableViewDelegate, UITableViewDataSource>
@property(nonatomic, copy) NSArray<NSString *> *icons;
@property(nonatomic) BOOL decimal;
@property(nonatomic, copy) NSString *kind;
@property(nonatomic) BOOL checkbox;
@property(nonatomic) Action callback;
@property(nonatomic) NUIOwner owner;
@property(nonatomic, copy) NSString *symbol;
@property(nonatomic, copy) NSArray<NSString *> *items;
@property(nonatomic) NSInteger selection;
@end
@implementation NUIMobileAction
- (void)changed:(id)sender {
  if ([_kind isEqual:@"radio"]) {
    UIButton *option = sender;
    _selection = option.tag;
    for (UIButton *other in ((UIStackView *)option.superview).arrangedSubviews)
      other.selected = other == option;
  }
  if ([_kind isEqual:@"discrete"]) {
    UISlider *slider = sender;
    slider.value = roundf(slider.value);
  }
  if (_checkbox) {
    UIButton *button = sender;
    button.selected = !button.selected;
  }
  Action callback = _callback;
  if (callback) nuiInvoke(_owner, ^{ callback(); });
}
- (NSInteger)tableView:(UITableView *)table numberOfRowsInSection:(NSInteger)section {
  return _items.count;
}
- (UITableViewCell *)tableView:(UITableView *)table cellForRowAtIndexPath:(NSIndexPath *)index {
  UITableViewCell *cell = [table dequeueReusableCellWithIdentifier:@"destination"];
  if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"destination"];
  cell.textLabel.text = _items[index.row];
  cell.imageView.image = index.row < _icons.count ? [UIImage systemImageNamed:_icons[index.row]] : nil;
  return cell;
}
- (void)tableView:(UITableView *)table didSelectRowAtIndexPath:(NSIndexPath *)index {
  [self changed:table];
}
- (void)tabBar:(UITabBar *)bar didSelectItem:(UITabBarItem *)item {
  [self changed:bar];
}
- (void)textViewDidChange:(UITextView *)view { [self changed:view]; }
- (BOOL)textField:(UITextField *)field shouldChangeCharactersInRange:(NSRange)range
  replacementString:(NSString *)text {
  return nuiNumberEdit([field.text stringByReplacingCharactersInRange:range withString:text], _decimal);
}
- (void)searchBar:(UISearchBar *)bar textDidChange:(NSString *)text {
  [self changed:bar];
}
@end

static void configureField(UITextField *field, NSString *purpose, NUIMobileAction *target) {
  if (!purpose) return;
  field.autocorrectionType = UITextAutocorrectionTypeNo;
  field.autocapitalizationType = UITextAutocapitalizationTypeNone;
  if ([@[@"name", @"namePrefix", @"givenName", @"middleName", @"familyName", @"nameSuffix",
         @"jobTitle", @"organizationName", @"location", @"fullStreetAddress", @"streetAddressLine1",
         @"streetAddressLine2", @"addressCity", @"addressState", @"addressCityAndState",
         @"sublocality", @"countryName"] containsObject:purpose])
    field.autocapitalizationType = UITextAutocapitalizationTypeWords;
  field.textContentType = @{
    NUI_CONTACT_HINTS(UITextContentType),
    @"username": UITextContentTypeUsername, @"email": UITextContentTypeEmailAddress,
    @"phone": UITextContentTypeTelephoneNumber, @"url": UITextContentTypeURL,
    @"postal": UITextContentTypePostalCode, @"code": UITextContentTypeOneTimeCode,
  }[purpose];
  if ([purpose isEqual:@"email"]) field.keyboardType = UIKeyboardTypeEmailAddress;
  else if ([purpose isEqual:@"phone"]) field.keyboardType = UIKeyboardTypePhonePad;
  else if ([purpose isEqual:@"url"]) field.keyboardType = UIKeyboardTypeURL;
  else if ([purpose isEqual:@"code"]) field.keyboardType = UIKeyboardTypeNumberPad;
  else if ([purpose isEqual:@"integer"] || [purpose isEqual:@"decimal"]) {
    target.decimal = [purpose isEqual:@"decimal"];
    field.delegate = target;
    field.keyboardType = target.decimal ? UIKeyboardTypeDecimalPad : UIKeyboardTypeNumberPad;
    field.textAlignment = NSTextAlignmentRight;
  }
}

static char targetKey;
static NUIMobileAction *targetFor(UIView *view) {
  return objc_getAssociatedObject(view, &targetKey);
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

static void selectItem(UIButton *button, NSInteger index) {
  NUIMobileAction *target = targetFor(button);
  target.selection = index;
  BOOL menu = [target.kind isEqual:@"menu"];
  if (!menu) [button setTitle:target.items[index] forState:UIControlStateNormal];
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
      action.state = !menu && i == index ? UIMenuElementStateOn : UIMenuElementStateOff;
      [actions addObject:action];
    }];
    button.menu = [UIMenu menuWithChildren:actions];
    button.showsMenuAsPrimaryAction = YES;
  }
}

void *nui_uikit_create_control(const NUIConfig *config, Action callback, void *api) {
  NSString *kind = @(config->kind);
  NUIMobileAction *target = [NUIMobileAction new];
  if (callback) {
    target.owner = nuiOwner(api);
    if (!target.owner.isolate) return NULL;
    target.callback = callback;
  }
  UIView *view;
  UIControlEvents events = UIControlEventValueChanged;
  target.kind = kind;
  if ([kind isEqual:@"action"] || [kind isEqual:@"icon"]) {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    if (@available(iOS 15.0, *)) {
      NSString *style = nuiString(config->style);
      UIButtonConfiguration *appearance = [UIButtonConfiguration plainButtonConfiguration];
      if ([style isEqual:@"filled"]) appearance = [UIButtonConfiguration filledButtonConfiguration];
      if ([style isEqual:@"bordered"] || [style isEqual:@"glass"])
        appearance = [UIButtonConfiguration borderedButtonConfiguration];
      if (@available(iOS 26.0, *)) {
        if ([style isEqual:@"glass"]) appearance = [UIButtonConfiguration glassButtonConfiguration];
      }
      appearance.imagePadding = 6;
      button.configuration = appearance;
    }
    if (config->symbol.data) [button setImage:[UIImage systemImageNamed:nuiString(config->symbol)] forState:UIControlStateNormal];
    button.accessibilityLabel = nuiString(config->label);
    events = UIControlEventTouchUpInside;
    view = button;
  } else if ([kind isEqual:@"toggleButton"] || [kind isEqual:@"disclosure"]) {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    if ([kind isEqual:@"disclosure"]) {
      [button setImage:[UIImage systemImageNamed:@"chevron.forward"] forState:UIControlStateNormal];
      [button setImage:[UIImage systemImageNamed:@"chevron.down"] forState:UIControlStateSelected];
      button.accessibilityLabel = @"Show details";
    } else {
      [button setTitle:nuiString(config->title) forState:UIControlStateNormal];
      [button setImage:[UIImage systemImageNamed:@"checkmark"] forState:UIControlStateSelected];
    }
    target.checkbox = YES;
    events = UIControlEventTouchUpInside;
    view = button;
  } else if ([kind isEqual:@"radio"]) {
    UIStackView *stack = [UIStackView new];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.distribution = UIStackViewDistributionFillEqually;
    for (NSString *name in nuiStrings(config->items)) {
      UIButton *option = [UIButton buttonWithType:UIButtonTypeSystem];
      option.tag = stack.arrangedSubviews.count;
      option.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeading;
      [option setTitle:name forState:UIControlStateNormal];
      [option setImage:[UIImage systemImageNamed:@"circle"] forState:UIControlStateNormal];
      [option setImage:[UIImage systemImageNamed:@"largecircle.fill.circle"] forState:UIControlStateSelected];
      [option addTarget:target action:@selector(changed:) forControlEvents:UIControlEventTouchUpInside];
      [stack addArrangedSubview:option];
    }
    view = stack;
  } else if ([kind isEqual:@"discrete"]) {
    UISlider *slider = [UISlider new];
    slider.maximumValue = config->divisions;
    view = slider;
  } else if ([kind isEqual:@"combo"]) {
    if (@available(iOS 14.0, *)) {
      UITextField *field = [UITextField new];
      field.borderStyle = UITextBorderStyleRoundedRect;
      field.placeholder = nuiString(config->placeholder);
      UIButton *menu = [UIButton buttonWithType:UIButtonTypeSystem];
      [menu setImage:[UIImage systemImageNamed:@"chevron.down"] forState:UIControlStateNormal];
      menu.frame = CGRectMake(0, 0, 36, 34);
      NSMutableArray *actions = [NSMutableArray array];
      __weak UITextField *weakField = field;
      for (NSString *name in nuiStrings(config->items)) {
        [actions addObject:[UIAction actionWithTitle:name image:nil identifier:nil handler:^(UIAction *sender) {
          UITextField *current = weakField;
          if (!current || !targetFor(current)) return;
          current.text = name;
          [targetFor(current) changed:current];
        }]];
      }
      menu.menu = [UIMenu menuWithChildren:actions];
      menu.showsMenuAsPrimaryAction = YES;
      field.rightView = menu;
      field.rightViewMode = UITextFieldViewModeAlways;
      events = UIControlEventEditingChanged;
      view = field;
    } else return NULL;
  } else if ([kind isEqual:@"toggle"]) {
    view = [UISwitch new];
  } else if ([kind isEqual:@"checkbox"]) {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setImage:[UIImage systemImageNamed:@"square"] forState:UIControlStateNormal];
    [button setImage:[UIImage systemImageNamed:@"checkmark.square.fill"] forState:UIControlStateSelected];
    button.accessibilityLabel = @"Checkbox";
    target.checkbox = YES;
    events = UIControlEventTouchUpInside;
    view = button;
  } else if ([kind isEqual:@"color"]) {
    if (@available(iOS 14.0, *)) {
      UIColorWell *well = [UIColorWell new];
      well.supportsAlpha = NO;
      view = well;
    } else return NULL;
  } else if ([kind isEqual:@"pages"]) {
    UIPageControl *pages = [UIPageControl new];
    pages.numberOfPages = config->pages;
    pages.pageIndicatorTintColor = UIColor.tertiaryLabelColor;
    pages.currentPageIndicatorTintColor = UIColor.labelColor;
    view = pages;
  } else if ([kind isEqual:@"rating"]) {
    view = [[UISegmentedControl alloc] initWithItems:@[@"0", @"1", @"2", @"3", @"4", @"5"]];
  } else if ([kind isEqual:@"slider"]) {
    UISlider *slider = [UISlider new];
    slider.minimumValue = config->minimum;
    slider.maximumValue = config->maximum;
    view = slider;
  } else if ([kind isEqual:@"stepper"]) {
    UIStepper *stepper = [UIStepper new];
    stepper.minimumValue = config->minimum;
    stepper.maximumValue = config->maximum;
    stepper.stepValue = config->step;
    view = stepper;
  } else if ([kind isEqual:@"sidebar"] || [kind isEqual:@"list"]) {
    target.items = nuiStrings(config->items);
    target.icons = nuiStrings(config->icons);
    UITableView *table = [[UITableView alloc] initWithFrame:(CGRect){0} style:([kind isEqual:@"list"] ? UITableViewStylePlain : UITableViewStyleInsetGrouped)];
    table.delegate = target;
    table.dataSource = target;
    [table reloadData];
    view = table;
  } else if ([kind isEqual:@"navigation"]) {
    UINavigationBar *bar = [UINavigationBar new];
    UINavigationItem *item = [[UINavigationItem alloc] initWithTitle:@""];
    if (config->back) {
      item.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Back"
          style:UIBarButtonItemStylePlain target:target action:@selector(changed:)];
    }
    bar.items = @[item];
    view = bar;
  } else if ([kind isEqual:@"tabs"]) {
    UITabBar *bar = [UITabBar new];
    NSMutableArray *items = [NSMutableArray array];
    for (NSString *title in nuiStrings(config->items)) {
      UITabBarItem *item = [[UITabBarItem alloc] initWithTitle:title image:nil tag:items.count];
      [items addObject:item];
    }
    bar.items = items;
    bar.delegate = target;
    view = bar;
  } else if ([kind isEqual:@"segments"]) {
    view = [[UISegmentedControl alloc] initWithItems:nuiStrings(config->items)];
  } else if ([kind isEqual:@"picker"] || [kind isEqual:@"menu"]) {
    if (@available(iOS 14.0, *)) {
      target.items = nuiStrings(config->items);
      UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
      [button setTitle:nuiString(config->title) forState:UIControlStateNormal];
      view = button;
    } else return NULL;
  } else if ([kind isEqual:@"calendar"]) {
    if (@available(iOS 14.0, *)) {
      UIDatePicker *picker = [UIDatePicker new];
      picker.datePickerMode = UIDatePickerModeDate;
      picker.preferredDatePickerStyle = UIDatePickerStyleInline;
      view = picker;
    } else return NULL;
  } else if ([@[@"date", @"time", @"datetime"] containsObject:kind]) {
    UIDatePicker *picker = [UIDatePicker new];
    picker.datePickerMode = [kind isEqual:@"time"] ? UIDatePickerModeTime :
        [kind isEqual:@"datetime"] ? UIDatePickerModeDateAndTime : UIDatePickerModeDate;
    if (@available(iOS 14.0, *)) picker.preferredDatePickerStyle = UIDatePickerStyleCompact;
    view = picker;
  } else if ([kind isEqual:@"progress"] || [kind isEqual:@"level"]) {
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
    search.placeholder = nuiString(config->placeholder);
    search.searchBarStyle = UISearchBarStyleMinimal;
    search.delegate = target;
    view = search;
  } else if ([kind isEqual:@"area"] || [kind isEqual:@"selectable"]) {
    UITextView *editor = [UITextView new];
    editor.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    editor.backgroundColor = UIColor.secondarySystemBackgroundColor;
    if ([kind isEqual:@"selectable"]) {
      editor.editable = NO;
      editor.backgroundColor = UIColor.clearColor;
    }
    editor.delegate = target;
    view = editor;
  } else if ([kind isEqual:@"text"] || [kind isEqual:@"secure"]) {
    UITextField *field = [UITextField new];
    configureField(field, nuiString(config->purpose), target);
    field.placeholder = nuiString(config->placeholder);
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
  if (IS(UIStackView)) {
    CGFloat width = 0;
    for (UIView *option in AS(UIStackView).arrangedSubviews) width = MAX(width, option.intrinsicContentSize.width);
    return CGSizeMake(MAX(width, 120), AS(UIStackView).arrangedSubviews.count * 44);
  }
  if ([targetFor(view).kind isEqual:@"calendar"]) return CGSizeMake(MAX(320, size.width), MAX(340, size.height));
  if (IS(UITableView)) return CGSizeMake(240, 280);
  if (IS(UINavigationBar)) return CGSizeMake(240, 44);
  if (IS(UITabBar)) return CGSizeMake(240, 50);
  if (IS(UITextView)) return CGSizeMake(200, 80);
  if (IS(UIButton) && targetFor(view).checkbox) return CGSizeMake(MAX(44, size.width + 24), 44);
  if (@available(iOS 14.0, *)) {
    if (IS(UIColorWell)) return CGSizeMake(44, 44);
  }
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

void nui_uikit_write_double(UIView *view, double value) {
  if (IS(UISlider)) AS(UISlider).value = value;
  else if (IS(UIStepper)) AS(UIStepper).value = value;
  else if (IS(UIProgressView)) {
    AS(UIProgressView).progress = value;
    if ([targetFor(view).kind isEqual:@"level"]) AS(UIProgressView).progressTintColor =
        value >= 0.9 ? UIColor.systemRedColor :
        value >= 0.7 ? UIColor.systemOrangeColor : UIColor.systemGreenColor;
  }
}

double nui_uikit_read_double(UIView *view) {
  if (IS(UISlider)) return AS(UISlider).value;
  if (IS(UIStepper)) return AS(UIStepper).value;
  return AS(UIProgressView).progress;
}

void nui_uikit_write_integer(UIView *view, int64_t value) {
  if (@available(iOS 14.0, *)) {
    if (IS(UIColorWell)) {
      AS(UIColorWell).selectedColor = [UIColor colorWithRed:nuiChannel(value, 16)
          green:nuiChannel(value, 8) blue:nuiChannel(value, 0) alpha:1];
      return;
    }
  }
  if (IS(UIStackView)) {
    targetFor(view).selection = value;
    for (UIButton *option in AS(UIStackView).arrangedSubviews)
      option.selected = option.tag == value;
  } else if (IS(UITableView)) {
    NSIndexPath *index = [NSIndexPath indexPathForRow:value inSection:0];
    [AS(UITableView) selectRowAtIndexPath:index animated:NO scrollPosition:UITableViewScrollPositionNone];
  } else if (IS(UITabBar)) AS(UITabBar).selectedItem = AS(UITabBar).items[value];
  else if (IS(UIPageControl)) AS(UIPageControl).currentPage = value;
  else if (IS(UISwitch)) AS(UISwitch).on = value != 0;
  else if (IS(UISegmentedControl)) AS(UISegmentedControl).selectedSegmentIndex = value;
  else if (IS(UIButton)) {
    if (targetFor(view).checkbox) AS(UIButton).selected = value != 0;
    else selectItem(AS(UIButton), value);
  } else if (IS(UIDatePicker)) AS(UIDatePicker).date = [NSDate dateWithTimeIntervalSince1970:value / 1000.0];
  else if (IS(UISlider)) AS(UISlider).value = value;
  else if (IS(UIActivityIndicatorView)) {
    if (value) [AS(UIActivityIndicatorView) startAnimating];
    else [AS(UIActivityIndicatorView) stopAnimating];
  }
}

int64_t nui_uikit_read_integer(UIView *view) {
  if (@available(iOS 14.0, *)) {
    if (IS(UIColorWell)) {
      CGFloat r = 0, g = 0, b = 0;
      [AS(UIColorWell).selectedColor getRed:&r green:&g blue:&b alpha:NULL];
      return nuiRGB(r, g, b);
    }
  }
  if (IS(UIStackView)) return targetFor(view).selection;
  if (IS(UISlider)) return lroundf(AS(UISlider).value);
  if (IS(UITableView)) return AS(UITableView).indexPathForSelectedRow.row;
  if (IS(UITabBar)) return AS(UITabBar).selectedItem.tag;
  if (IS(UIPageControl)) return AS(UIPageControl).currentPage;
  if (IS(UISwitch)) return AS(UISwitch).on;
  if (IS(UISegmentedControl)) return AS(UISegmentedControl).selectedSegmentIndex;
  if (IS(UIButton)) {
    NUIMobileAction *target = targetFor(view);
    return target.checkbox ? AS(UIButton).selected : target.selection;
  }
  if (IS(UIDatePicker)) return llround(AS(UIDatePicker).date.timeIntervalSince1970 * 1000);
  return AS(UIActivityIndicatorView).isAnimating;
}

void nui_uikit_write_string(UIView *view, const unichar *data, intptr_t length) {
  NSString *value = [NSString stringWithCharacters:data length:length];
  if (IS(UIButton)) {
    NUIMobileAction *target = targetFor(view);
    if ([target.kind isEqual:@"icon"]) {
      target.symbol = value;
      [AS(UIButton) setImage:[UIImage systemImageNamed:value] forState:UIControlStateNormal];
    } else [AS(UIButton) setTitle:value forState:UIControlStateNormal];
  } else if (IS(UINavigationBar)) AS(UINavigationBar).topItem.title = value;
  else if (IS(UITextView)) AS(UITextView).text = value;
  else if (IS(UITextField)) AS(UITextField).text = value;
  else if (IS(UISearchBar)) AS(UISearchBar).text = value;
  else if (IS(UIImageView)) {
    targetFor(view).symbol = value;
    AS(UIImageView).image = [UIImage systemImageNamed:value];
  }
}

NUIString nui_uikit_read_string(UIView *view) {
  NSString *value = nil;
  if (IS(UIButton)) {
    NUIMobileAction *target = targetFor(view);
    value = [target.kind isEqual:@"icon"] ? target.symbol : [AS(UIButton) titleForState:UIControlStateNormal];
  } else if (IS(UINavigationBar)) value = AS(UINavigationBar).topItem.title;
  else if (IS(UITextView)) value = AS(UITextView).text ?: @"";
  else if (IS(UITextField)) value = AS(UITextField).text ?: @"";
  else if (IS(UISearchBar)) value = AS(UISearchBar).text ?: @"";
  else if (IS(UIImageView)) value = targetFor(view).symbol;
  return nuiCopyString(value);
}
#undef IS
#undef AS

#import <objc/runtime.h>
#import <QuartzCore/QuartzCore.h>
#import "nui_values.h"

@interface NUINavigationBar : NSStackView
@property(nonatomic, strong) NSTextField *heading;
@end
@implementation NUINavigationBar
@end

@interface NUINumberFormatter : NSFormatter
@property(nonatomic) BOOL decimal;
@end
@implementation NUINumberFormatter
- (NSString *)stringForObjectValue:(id)value { return [value description]; }
- (BOOL)getObjectValue:(id *)object forString:(NSString *)text errorDescription:(NSString **)error {
  if (object) *object = text;
  return YES;
}
- (BOOL)isPartialStringValid:(NSString *)text newEditingString:(NSString **)replacement
            errorDescription:(NSString **)error {
  return nuiNumberEdit(text, _decimal);
}
@end

static void configureField(NSTextField *field, NSString *purpose) {
  if (!purpose) return;
  field.automaticTextCompletionEnabled = NO;
  if (@available(macOS 14.0, *)) {
    field.contentType = @{
      NUI_CONTACT_HINTS(NSTextContentType),
      @"username": NSTextContentTypeUsername, @"email": NSTextContentTypeEmailAddress,
      @"phone": NSTextContentTypeTelephoneNumber, @"url": NSTextContentTypeURL,
      @"postal": NSTextContentTypePostalCode, @"code": NSTextContentTypeOneTimeCode,
    }[purpose];
  }
  if ([purpose isEqual:@"integer"] || [purpose isEqual:@"decimal"]) {
    NUINumberFormatter *formatter = [NUINumberFormatter new];
    formatter.decimal = [purpose isEqual:@"decimal"];
    field.formatter = formatter;
    field.alignment = NSTextAlignmentRight;
  }
}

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
@interface NUIAction : NSObject <NSTableViewDataSource, NSTableViewDelegate>
@property(nonatomic, copy) NSArray<NSString *> *items;
@property(nonatomic, copy) NSArray<NSString *> *icons;
@property(nonatomic) BOOL selecting;
@property(nonatomic, copy) NSString *kind;
@property(nonatomic) NSInteger selection;
@property(nonatomic) Action callback;
@property(nonatomic) NUIOwner owner;
@property(nonatomic, copy) NSString *symbol;
@property(nonatomic) BOOL running;
@end
@implementation NUIAction
- (NSInteger)numberOfRowsInTableView:(NSTableView *)table { return _items.count; }
- (NSView *)tableView:(NSTableView *)table viewForTableColumn:(NSTableColumn *)column row:(NSInteger)row {
  NSTextField *label = [NSTextField labelWithString:_items[row]];
  label.font = [NSFont systemFontOfSize:14 weight:NSFontWeightMedium];
  label.lineBreakMode = NSLineBreakByTruncatingTail;
  NSStackView *line = [NSStackView new];
  line.orientation = NSUserInterfaceLayoutOrientationHorizontal;
  line.alignment = NSLayoutAttributeCenterY;
  line.spacing = 9;
  if (row < _icons.count) {
    NSImage *image = [NSImage imageWithSystemSymbolName:_icons[row] accessibilityDescription:nil];
    NSImageView *icon = [NSImageView imageViewWithImage:image];
    icon.contentTintColor = NSColor.controlAccentColor;
    [icon.widthAnchor constraintEqualToConstant:20].active = YES;
    [line addArrangedSubview:icon];
  }
  [line addArrangedSubview:label];
  return line;
}
- (void)tableViewSelectionDidChange:(NSNotification *)note {
  NSTableView *table = note.object;
  if (!_selecting && table.selectedRow >= 0) [self changed:table];
}
- (void)comboSelected:(NSNotification *)note {
  NSComboBox *box = note.object;
  if (box.indexOfSelectedItem < 0 || _selecting) return;
  box.stringValue = box.objectValueOfSelectedItem;
  [self changed:box];
}
- (void)changed:(id)sender {
  if (_selecting) return;
  if ([_kind isEqual:@"radio"]) {
    NSButton *button = sender;
    _selection = button.tag;
    for (NSButton *other in ((NSStackView *)button.superview).arrangedSubviews)
      other.state = other == button ? NSControlStateValueOn : NSControlStateValueOff;
  }
  if ([_kind isEqual:@"menu"]) _selection = ((NSMenuItem *)sender).tag;
  Action callback = _callback;
  if (callback) nuiInvoke(_owner, ^{ callback(); });
}
@end

static char targetKey;
static NUIAction *targetFor(NSView *view) {
  return objc_getAssociatedObject(view, &targetKey);
}

static void nuiDisconnect(NSView *view) {
  NUIAction *target = targetFor(view);
  if (!target) return;
  target.callback = NULL;
  [NSNotificationCenter.defaultCenter removeObserver:target];
  objc_setAssociatedObject(view, &targetKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

void *nui_appkit_retain_view(NSView *view) {
  if (![view isKindOfClass:NSView.class] || view.superview) return NULL;
  return (__bridge_retained void *)view;
}

// Keep in sync with ControlConfig in bindings.dart. Configuration buffers
// are borrowed from the Dart arena only while creating the control.
typedef struct { unichar *data; intptr_t length; } NUIString;
typedef struct { NUIString *data; intptr_t length; } NUIStrings;
typedef struct {
  const char *kind;
  double minimum, maximum, step;
  intptr_t pages, divisions;
  NUIString title, label, symbol, style, placeholder, purpose;
  NUIStrings items, icons;
  bool back;
} NUIConfig;

static NSString *nuiString(NUIString value) {
  return value.data ? [NSString stringWithCharacters:value.data length:value.length] : nil;
}

static NSArray<NSString *> *nuiStrings(NUIStrings list) {
  NSMutableArray *values = [NSMutableArray arrayWithCapacity:list.length];
  for (intptr_t i = 0; i < list.length; i++) [values addObject:nuiString(list.data[i])];
  return values;
}

void *nui_appkit_create_control(const NUIConfig *config, Action callback, void *api) {
  NSString *kind = @(config->kind);
  NSView *view;
  NUIAction *target = [NUIAction new];
  if (callback) {
    target.owner = nuiOwner(api);
    if (!target.owner.isolate) return NULL;
    target.callback = callback;
  }
  target.kind = kind;
  if ([kind isEqual:@"action"] || [kind isEqual:@"icon"]) {
    NSButton *button = [NSButton buttonWithTitle:@"" target:nil action:NULL];
    NSString *style = nuiString(config->style);
    if ([style isEqual:@"plain"]) {
      button.bordered = NO;
      button.contentTintColor = NSColor.controlAccentColor;
    } else if ([style isEqual:@"filled"]) {
      button.bezelColor = NSColor.controlAccentColor;
    } else if ([style isEqual:@"glass"]) {
      if (@available(macOS 26.0, *)) button.bezelStyle = NSBezelStyleGlass;
    }
    if ([kind isEqual:@"icon"]) {
      button.imagePosition = NSImageOnly;
      button.accessibilityLabel = nuiString(config->label);
      button.toolTip = button.accessibilityLabel;
    } else if (config->symbol.data) {
      button.imagePosition = NSImageLeading;
      button.image = [NSImage imageWithSystemSymbolName:nuiString(config->symbol) accessibilityDescription:nil];
    }
    view = button;
  } else if ([kind isEqual:@"toggleButton"] || [kind isEqual:@"disclosure"]) {
    NSButton *button = [NSButton buttonWithTitle:nuiString(config->title) ?: @"" target:nil action:NULL];
    [button setButtonType:NSButtonTypePushOnPushOff];
    if ([kind isEqual:@"disclosure"]) {
      button.bezelStyle = NSBezelStyleDisclosure;
      button.accessibilityLabel = @"Show details";
    }
    view = button;
  } else if ([kind isEqual:@"menu"]) {
    NSPopUpButton *menu = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:YES];
    [menu addItemWithTitle:nuiString(config->title) ?: @""];
    for (NSString *name in nuiStrings(config->items)) {
      NSMenuItem *item = [[NSMenuItem alloc] initWithTitle:name action:@selector(changed:) keyEquivalent:@""];
      item.target = target;
      item.tag = menu.numberOfItems - 1;
      [menu.menu addItem:item];
    }
    view = menu;
  } else if ([kind isEqual:@"radio"]) {
    NSStackView *stack = [NSStackView new];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeLeading;
    stack.spacing = 6;
    for (NSString *name in nuiStrings(config->items)) {
      NSButton *option = [NSButton radioButtonWithTitle:name target:target action:@selector(changed:)];
      option.tag = stack.arrangedSubviews.count;
      [stack addArrangedSubview:option];
    }
    view = stack;
  } else if ([kind isEqual:@"level"]) {
    NSLevelIndicator *meter = [NSLevelIndicator new];
    meter.levelIndicatorStyle = NSLevelIndicatorStyleContinuousCapacity;
    meter.minValue = 0;
    meter.maxValue = 1;
    meter.warningValue = 0.7;
    meter.criticalValue = 0.9;
    view = meter;
  } else if ([kind isEqual:@"discrete"]) {
    NSSlider *slider = [NSSlider new];
    slider.minValue = 0;
    slider.maxValue = config->divisions;
    slider.numberOfTickMarks = slider.maxValue + 1;
    slider.allowsTickMarkValuesOnly = YES;
    slider.continuous = YES;
    view = slider;
  } else if ([kind isEqual:@"selectable"]) {
    NSTextField *label = [NSTextField labelWithString:@""];
    label.selectable = YES;
    label.lineBreakMode = NSLineBreakByTruncatingTail;
    view = label;
  } else if ([kind isEqual:@"combo"]) {
    NSComboBox *combo = [NSComboBox new];
    [combo addItemsWithObjectValues:nuiStrings(config->items)];
    combo.placeholderString = nuiString(config->placeholder);
    combo.completes = YES;
    [NSNotificationCenter.defaultCenter addObserver:target selector:@selector(comboSelected:)
        name:NSComboBoxSelectionDidChangeNotification object:combo];
    [NSNotificationCenter.defaultCenter addObserver:target selector:@selector(changed:)
        name:NSControlTextDidChangeNotification object:combo];
    view = combo;
  } else if ([kind isEqual:@"toggle"]) {
    view = [NSSwitch new];
  } else if ([kind isEqual:@"checkbox"]) {
    view = [NSButton checkboxWithTitle:@"" target:nil action:NULL];
  } else if ([kind isEqual:@"color"]) {
    NSColorWell *well = [NSColorWell new];
    if (@available(macOS 13.0, *)) well.colorWellStyle = NSColorWellStyleMinimal;
    view = well;
  } else if ([kind isEqual:@"rating"]) {
    NSLevelIndicator *rating = [NSLevelIndicator new];
    rating.levelIndicatorStyle = NSLevelIndicatorStyleRating;
    rating.minValue = 0;
    rating.maxValue = 5;
    rating.editable = YES;
    rating.placeholderVisibility = NSLevelIndicatorPlaceholderVisibilityAlways;
    view = rating;
  } else if ([kind isEqual:@"pages"]) {
    NSMutableArray *labels = [NSMutableArray array];
    NSInteger pages = config->pages;
    for (NSInteger i = 1; i <= pages; i++) [labels addObject:@(i).stringValue];
    view = [NSSegmentedControl segmentedControlWithLabels:labels
        trackingMode:NSSegmentSwitchTrackingSelectOne target:nil action:NULL];
  } else if ([kind isEqual:@"slider"]) {
    NSSlider *slider = [NSSlider new];
    slider.minValue = config->minimum;
    slider.maxValue = config->maximum;
    slider.continuous = YES;
    view = slider;
  } else if ([kind isEqual:@"stepper"]) {
    NSStepper *stepper = [NSStepper new];
    stepper.minValue = config->minimum;
    stepper.maxValue = config->maximum;
    stepper.increment = config->step;
    stepper.valueWraps = NO;
    view = stepper;
  } else if ([kind isEqual:@"sidebar"] || [kind isEqual:@"list"]) {
    target.items = nuiStrings(config->items);
    target.icons = nuiStrings(config->icons);
    NSTableView *table = [NSTableView new];
    table.headerView = nil;
    BOOL list = [kind isEqual:@"list"];
    table.style = list ? NSTableViewStyleFullWidth : NSTableViewStyleSourceList;
    table.usesAlternatingRowBackgroundColors = list;
    table.backgroundColor = NSColor.clearColor;
    table.allowsEmptySelection = NO;
    table.rowHeight = 34;
    table.dataSource = target;
    NSTableColumn *column = [[NSTableColumn alloc] initWithIdentifier:@"destinations"];
    column.resizingMask = NSTableColumnAutoresizingMask;
    [table addTableColumn:column];
    NSScrollView *scroll = [NSScrollView new];
    scroll.drawsBackground = NO;
    scroll.hasVerticalScroller = YES;
    scroll.documentView = table;
    [table reloadData];
    table.delegate = target;
    view = scroll;
  } else if ([kind isEqual:@"navigation"]) {
    NUINavigationBar *bar = [NUINavigationBar new];
    bar.orientation = NSUserInterfaceLayoutOrientationHorizontal;
    bar.alignment = NSLayoutAttributeCenterY;
    if (config->back) {
      NSButton *back = [NSButton buttonWithTitle:@"Back" target:target action:@selector(changed:)];
      back.image = [NSImage imageWithSystemSymbolName:@"chevron.backward" accessibilityDescription:nil];
      back.imagePosition = NSImageLeading;
      [bar addArrangedSubview:back];
    }
    bar.heading = [NSTextField labelWithString:@""];
    bar.heading.font = [NSFont boldSystemFontOfSize:16];
    bar.heading.lineBreakMode = NSLineBreakByTruncatingTail;
    [bar addArrangedSubview:bar.heading];
    view = bar;
  } else if ([kind isEqual:@"segments"] || [kind isEqual:@"tabs"]) {
    view = [NSSegmentedControl segmentedControlWithLabels:nuiStrings(config->items)
        trackingMode:NSSegmentSwitchTrackingSelectOne target:nil action:NULL];
  } else if ([kind isEqual:@"picker"]) {
    NSPopUpButton *picker = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
    [picker addItemsWithTitles:nuiStrings(config->items)];
    view = picker;
  } else if ([kind isEqual:@"calendar"]) {
    NSDatePicker *picker = [NSDatePicker new];
    picker.datePickerStyle = NSDatePickerStyleClockAndCalendar;
    picker.datePickerElements = NSDatePickerElementFlagYearMonthDay;
    view = picker;
  } else if ([@[@"date", @"time", @"datetime"] containsObject:kind]) {
    NSDatePicker *picker = [NSDatePicker new];
    picker.datePickerStyle = NSDatePickerStyleTextFieldAndStepper;
    picker.datePickerElements =
        ([kind isEqual:@"time"] ? 0 : NSDatePickerElementFlagYearMonthDay) |
        ([kind isEqual:@"date"] ? 0 : NSDatePickerElementFlagHourMinute);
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
  } else if ([kind isEqual:@"area"]) {
    NSScrollView *scroll = [NSTextView scrollableTextView];
    scroll.borderType = NSBezelBorder;
    NSTextView *editor = scroll.documentView;
    editor.richText = NO;
    editor.font = [NSFont systemFontOfSize:NSFont.systemFontSize];
    editor.textContainerInset = NSMakeSize(4, 6);
    [NSNotificationCenter.defaultCenter addObserver:target selector:@selector(changed:)
        name:NSTextDidChangeNotification object:editor];
    view = scroll;
  } else if ([kind isEqual:@"text"] || [kind isEqual:@"secure"] || [kind isEqual:@"search"]) {
    NSTextField *field = [kind isEqual:@"secure"] ? [NSSecureTextField new] :
        [kind isEqual:@"search"] ? [NSSearchField new] : [NSTextField new];
    configureField(field, nuiString(config->purpose));
    field.placeholderString = nuiString(config->placeholder);
    field.usesSingleLineMode = YES;
    field.bezelStyle = NSTextFieldRoundedBezel;
    [NSNotificationCenter.defaultCenter addObserver:target selector:@selector(changed:)
        name:NSControlTextDidChangeNotification object:field];
    view = field;
  } else {
    return NULL;
  }
  if ([view isKindOfClass:NSControl.class] && ![view isKindOfClass:NSTextField.class]
      && ![view isKindOfClass:NSImageView.class] && ![kind isEqual:@"menu"]) {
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
  if ([targetFor(view).kind isEqual:@"radio"]) {
    NSStackView *stack = (NSStackView *)view;
    CGFloat width = 0;
    for (NSView *option in stack.arrangedSubviews) width = MAX(width, option.intrinsicContentSize.width);
    return NSMakeSize(width, stack.arrangedSubviews.count * 26);
  }
  if ([targetFor(view).kind isEqual:@"calendar"]) return NSMakeSize(MAX(240, size.width), MAX(180, size.height));
  if (targetFor(view).items) return NSMakeSize(190, 280);
  if ([view isKindOfClass:NUINavigationBar.class]) return NSMakeSize(220, 36);
  if ([view isKindOfClass:NSScrollView.class]) return NSMakeSize(200, 80);
  if ([view isKindOfClass:NSColorWell.class]) return NSMakeSize(44, 26);
  if ([view isKindOfClass:NSLevelIndicator.class]) return NSMakeSize(110, 22);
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

// Range controls all implement doubleValue, including NSProgressIndicator.
void nui_appkit_write_double(id view, double value) {
  [view setDoubleValue:value];
}

double nui_appkit_read_double(id view) {
  return [view doubleValue];
}

void nui_appkit_write_integer(NSView *view, int64_t value) {
  NUIAction *target = targetFor(view);
  if ([target.kind isEqual:@"menu"]) target.selection = value;
  else if ([target.kind isEqual:@"radio"]) {
    target.selection = value;
    for (NSButton *option in AS(NSStackView).arrangedSubviews)
      option.state = option.tag == value ? NSControlStateValueOn : NSControlStateValueOff;
  } else if (target.items) {
    NSTableView *table = AS(NSScrollView).documentView;
    target.selecting = YES;
    [table selectRowIndexes:[NSIndexSet indexSetWithIndex:value] byExtendingSelection:NO];
    target.selecting = NO;
  } else if (IS(NSColorWell)) {
    AS(NSColorWell).color = [NSColor colorWithSRGBRed:nuiChannel(value, 16)
        green:nuiChannel(value, 8) blue:nuiChannel(value, 0) alpha:1];
  } else if (IS(NSSwitch)) AS(NSSwitch).state = value ? NSControlStateValueOn : NSControlStateValueOff;
  else if (IS(NSSegmentedControl)) AS(NSSegmentedControl).selectedSegment = value;
  else if (IS(NSPopUpButton)) [AS(NSPopUpButton) selectItemAtIndex:value];
  else if (IS(NSDatePicker)) AS(NSDatePicker).dateValue = [NSDate dateWithTimeIntervalSince1970:value / 1000.0];
  else if (IS(NSButton)) AS(NSButton).state = value ? NSControlStateValueOn : NSControlStateValueOff;
  else if (IS(NSProgressIndicator)) {
    target.running = value != 0;
    if (value) [AS(NSProgressIndicator) startAnimation:nil];
    else [AS(NSProgressIndicator) stopAnimation:nil];
  } else AS(NSControl).integerValue = value;
}

int64_t nui_appkit_read_integer(NSView *view) {
  NUIAction *target = targetFor(view);
  if ([target.kind isEqual:@"radio"] || [target.kind isEqual:@"menu"]) return target.selection;
  if (target.items) return ((NSTableView *)AS(NSScrollView).documentView).selectedRow;
  if (IS(NSColorWell)) {
    NSColor *color = [AS(NSColorWell).color colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    return nuiRGB(color.redComponent, color.greenComponent, color.blueComponent).integerValue;
  }
  if (IS(NSSwitch)) return AS(NSSwitch).state == NSControlStateValueOn;
  if (IS(NSSegmentedControl)) return AS(NSSegmentedControl).selectedSegment;
  if (IS(NSPopUpButton)) return AS(NSPopUpButton).indexOfSelectedItem;
  if (IS(NSButton)) return AS(NSButton).state == NSControlStateValueOn;
  if (IS(NSDatePicker)) return llround(AS(NSDatePicker).dateValue.timeIntervalSince1970 * 1000);
  if (IS(NSProgressIndicator)) return target.running;
  return AS(NSControl).integerValue;
}

void nui_appkit_write_string(NSView *view, const unichar *data, intptr_t length) {
  NSString *value = [NSString stringWithCharacters:data length:length];
  NUIAction *target = targetFor(view);
  if ([target.kind isEqual:@"action"]) AS(NSButton).title = value;
  else if ([target.kind isEqual:@"icon"]) {
    target.symbol = value;
    AS(NSButton).image = [NSImage imageWithSystemSymbolName:value accessibilityDescription:nil];
  } else if (IS(NUINavigationBar)) AS(NUINavigationBar).heading.stringValue = value;
  else if (IS(NSTextField)) {
    target.selecting = YES;
    AS(NSTextField).stringValue = value;
    target.selecting = NO;
  } else if (IS(NSScrollView)) ((NSTextView *)AS(NSScrollView).documentView).string = value;
  else if (IS(NSImageView)) {
    target.symbol = value;
    AS(NSImageView).image = [NSImage imageWithSystemSymbolName:value accessibilityDescription:value];
  }
}

NUIString nui_appkit_read_string(NSView *view) {
  NSString *value = nil;
  NUIAction *target = targetFor(view);
  if ([target.kind isEqual:@"action"]) value = AS(NSButton).title;
  else if ([target.kind isEqual:@"icon"] || IS(NSImageView)) value = target.symbol;
  else if (IS(NUINavigationBar)) value = AS(NUINavigationBar).heading.stringValue;
  else if (IS(NSTextField)) value = AS(NSTextField).stringValue;
  else if (IS(NSScrollView)) value = ((NSTextView *)AS(NSScrollView).documentView).string;
  if (!value) return (NUIString){0};

  // Return an owned copy, even for an empty string. NULL indicates failure.
  NSUInteger length = value.length;
  unichar *data = malloc(MAX(1, length) * sizeof(unichar));
  if (!data) return (NUIString){0};
  [value getCharacters:data range:NSMakeRange(0, length)];
  return (NUIString){data, (intptr_t)length};
}
#undef IS
#undef AS

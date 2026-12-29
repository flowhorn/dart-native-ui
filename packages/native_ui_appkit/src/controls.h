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
- (void)changed:(id)sender {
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

static id decode(const char *json) {
  NSData *data = [NSData dataWithBytes:json length:strlen(json)];
  return [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingFragmentsAllowed error:nil];
}

void *nui_appkit_control(const char *json, Action callback, void *api) {
  NSDictionary *config = decode(json);
  NSString *kind = config[@"kind"];
  NSView *view;
  NUIAction *target = [NUIAction new];
  if (callback) {
    target.owner = nuiOwner(api);
    if (!target.owner.isolate) return NULL;
    target.callback = callback;
  }
  if ([kind isEqual:@"toggle"]) {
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
    NSInteger pages = [config[@"pages"] integerValue];
    for (NSInteger i = 1; i <= pages; i++) [labels addObject:@(i).stringValue];
    view = [NSSegmentedControl segmentedControlWithLabels:labels
        trackingMode:NSSegmentSwitchTrackingSelectOne target:nil action:NULL];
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
  } else if ([kind isEqual:@"sidebar"]) {
    target.items = config[@"items"];
    target.icons = config[@"icons"];
    NSTableView *table = [NSTableView new];
    table.headerView = nil;
    table.style = NSTableViewStyleSourceList;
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
    if ([config[@"back"] boolValue]) {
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
    view = [NSSegmentedControl segmentedControlWithLabels:config[@"items"]
        trackingMode:NSSegmentSwitchTrackingSelectOne target:nil action:NULL];
  } else if ([kind isEqual:@"picker"]) {
    NSPopUpButton *picker = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
    [picker addItemsWithTitles:config[@"items"]];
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
    configureField(field, config[@"purpose"]);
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

void nui_appkit_write(NSView *view, const char *json) {
  id value = decode(json);
  if (targetFor(view).items) {
    NSTableView *table = AS(NSScrollView).documentView;
    targetFor(view).selecting = YES;
    [table selectRowIndexes:[NSIndexSet indexSetWithIndex:[value integerValue]] byExtendingSelection:NO];
    targetFor(view).selecting = NO;
  } else if (IS(NUINavigationBar)) AS(NUINavigationBar).heading.stringValue = value;
  else if (IS(NSTextField)) AS(NSTextField).stringValue = value;
  else if (IS(NSScrollView)) ((NSTextView *)AS(NSScrollView).documentView).string = value;
  else if (IS(NSColorWell)) {
    NSInteger rgb = [value integerValue];
    AS(NSColorWell).color = [NSColor colorWithSRGBRed:nuiChannel(rgb, 16)
        green:nuiChannel(rgb, 8) blue:nuiChannel(rgb, 0) alpha:1];
  }
  else if (IS(NSSwitch)) AS(NSSwitch).state = [value boolValue] ? NSControlStateValueOn : NSControlStateValueOff;
  else if (IS(NSSegmentedControl)) AS(NSSegmentedControl).selectedSegment = [value integerValue];
  else if (IS(NSPopUpButton)) [AS(NSPopUpButton) selectItemAtIndex:[value integerValue]];
  else if (IS(NSDatePicker)) AS(NSDatePicker).dateValue = [NSDate dateWithTimeIntervalSince1970:[value doubleValue]/1000];
  else if (IS(NSButton)) AS(NSButton).state = [value boolValue] ? NSControlStateValueOn : NSControlStateValueOff;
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
  id value;
  if (targetFor(view).items) value = @(((NSTableView *)AS(NSScrollView).documentView).selectedRow);
  else if (IS(NUINavigationBar)) value = AS(NUINavigationBar).heading.stringValue;
  else if (IS(NSTextField)) value = AS(NSTextField).stringValue;
  else if (IS(NSScrollView)) value = ((NSTextView *)AS(NSScrollView).documentView).string;
  else if (IS(NSLevelIndicator)) value = @(AS(NSLevelIndicator).integerValue);
  else if (IS(NSColorWell)) {
    NSColor *color = [AS(NSColorWell).color colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    value = nuiRGB(color.redComponent, color.greenComponent, color.blueComponent);
  }
  else if (IS(NSSwitch)) value = @(AS(NSSwitch).state == NSControlStateValueOn);
  else if (IS(NSSegmentedControl)) value = @(AS(NSSegmentedControl).selectedSegment);
  else if (IS(NSPopUpButton)) value = @(AS(NSPopUpButton).indexOfSelectedItem);
  else if (IS(NSButton)) value = @(AS(NSButton).state == NSControlStateValueOn);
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

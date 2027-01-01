// Exercise the UIKit bridge on a Mac using the iOS support frameworks.
#import "../src/uikit.m"

// Catalyst runs without a Dart engine. Model the VM's thread ownership
// contract here. The Zero tracking test uses the real Dart VM.
#include "internal/dart_api_dl_impl.h"
#include "dart_version.h"
static int token, enters, exits;
static Dart_Isolate owner = (Dart_Isolate)&token;
static Dart_Isolate current;
static bool owns = true;
static Dart_Isolate isolate(void) { return current; }
static Dart_Port port(void) { return 1; }
static bool ownsPort(Dart_Port p) { return owns && p == 1; }
static void enter(Dart_Isolate value) { assert(!current && value == owner); current = value; enters++; }
static void leave(void) { assert(current == owner); current = NULL; exits++; }
static const DartApiEntry entries[] = {
  {"Dart_CurrentIsolate", (Action)isolate},
  {"Dart_GetMainPortId", (Action)port},
  {"Dart_GetCurrentThreadOwnsIsolate", (Action)ownsPort},
  {"Dart_EnterIsolate", (Action)enter},
  {"Dart_ExitIsolate", leave},
  {NULL, NULL},
};
static DartApi api = {DART_API_DL_MAJOR_VERSION, DART_API_DL_MINOR_VERSION, entries};

static int count = 0;
static void notify(void) { assert(current == owner); count++; }

static UIView *create(NSString *kind) {
  unichar title[] = {'T', 'e', 's', 't'}, a = 'A', b = 'B';
  NUIString items[] = {{&a, 1}, {&b, 1}};
  NUIConfig config = {
    .kind = kind.UTF8String, .title = {title, 4}, .divisions = 5, .pages = 4,
    .maximum = 10, .step = 1, .items = {items, 2}, .back = true,
  };
  void *handle = nui_uikit_create_control(&config, notify, &api);
  assert(handle);
  UIView *view = (__bridge UIView *)handle;
  double size[2];
  nui_uikit_measure(view, size);
  printf("%s %.0f × %.0f\n", kind.UTF8String, size[0], size[1]);
  assert(size[0] > 0 && size[1] > 0);
  return view;
}

static UIView *integer(NSString *kind, int64_t value) {
  UIView *view = create(kind);
  nui_uikit_write_integer(view, value);
  assert(nui_uikit_read_integer(view) == value);
  return view;
}

static UIView *number(NSString *kind, double value) {
  UIView *view = create(kind);
  nui_uikit_write_double(view, value);
  assert(nui_uikit_read_double(view) == value);
  return view;
}

static UIView *text(NSString *kind, NSString *value) {
  UIView *view = create(kind);
  NUIString buffer = nuiCopyString(value);
  nui_uikit_write_string(view, buffer.data, buffer.length);
  free(buffer.data);
  NUIString result = nui_uikit_read_string(view);
  assert(result.data && [nuiString(result) isEqualToString:value]);
  free(result.data);
  return view;
}

int main(void) {
  @autoreleasepool {
    setbuf(stdout, NULL);
    current = owner;
    owns = false;
    assert(!nui_uikit_button("Unsupported", notify, &api));
    owns = true;
    void *glass = nui_uikit_glass(18);
    void *label = nui_uikit_label("Glass", 14);
    nui_uikit_add((__bridge UIView *)glass, (__bridge UIView *)label);
    assert(((__bridge UIView *)label).superview == ((__bridge UIVisualEffectView *)glass).contentView);
    void *other = nui_uikit_label("Other", 14);
    nui_uikit_add((__bridge UIView *)glass, (__bridge UIView *)other);
    UIView *content = ((__bridge UIView *)label).superview;
    nui_uikit_move_before((__bridge UIView *)other, (__bridge UIView *)label);
    assert(content.subviews.firstObject == (__bridge UIView *)other);
    nui_uikit_move_before((__bridge UIView *)other, nil);
    assert(content.subviews.lastObject == (__bridge UIView *)other);
    nui_uikit_release(other);
    nui_uikit_release(label);
    nui_uikit_release(glass);
    NSArray *views = @[
      integer(@"radio", 1), integer(@"list", 1), text(@"combo", @"Blue"),
      integer(@"toggleButton", 1), integer(@"disclosure", 0),
      text(@"icon", @"star"), text(@"action", @"Go"), integer(@"menu", 1),
      integer(@"calendar", 1767225600000), number(@"level", 0.75),
      integer(@"discrete", 3), text(@"selectable", @"Copy me"),
      text(@"text", @"Zoë 🌲\0after"), text(@"search", @"Moon"), text(@"text", @""),
      text(@"secure", @"abc"), integer(@"toggle", 1),
      number(@"stepper", 4), integer(@"segments", 1),
      integer(@"picker", 1), integer(@"date", 1767225600000),
      integer(@"checkbox", 1), integer(@"rating", 4), integer(@"pages", 2),
      integer(@"color", 1100550), text(@"area", @"Testing\n123"),
      integer(@"time", 1767225600000), integer(@"datetime", 1767225600000),
      integer(@"sidebar", 1), text(@"navigation", @"Library"), integer(@"tabs", 1),
      text(@"symbol", @"heart"), integer(@"activity", 1),
    ];
    for (NSString *purpose in @[@"username", @"email", @"phone", @"url", @"code", @"postal", @"givenName", @"countryName", @"addressCity", @"integer", @"decimal"]) {
      NUIConfig config = {.kind = "text", .purpose = nuiCopyString(purpose)};
      void *handle = nui_uikit_create_control(&config, notify, &api);
      free(config.purpose.data);
      UITextField *field = (__bridge UITextField *)handle;
      assert(field.textContentType.length || field.delegate);
      if (field.delegate) {
        assert(![field.delegate textField:field shouldChangeCharactersInRange:NSMakeRange(0, 0) replacementString:@"x"]);
        assert([field.delegate textField:field shouldChangeCharactersInRange:NSMakeRange(0, 0) replacementString:@"0."] == [purpose isEqual:@"decimal"]);
      }
      nui_uikit_release(handle);
    }
    UISlider *slider = (UISlider *)number(@"slider", 5.25);
    UIProgressView *bar = (UIProgressView *)number(@"progress", 0);

    slider.value = 8;
    // A command-line process lacks UIApplication's action dispatcher.
    // Check the installed target/action and invoke the same selector directly.
    NUIMobileAction *target = targetFor(slider);
    NSArray *selectors = [slider actionsForTarget:target forControlEvent:UIControlEventValueChanged];
    assert([selectors containsObject:@"changed:"]);
    [target changed:slider];
    assert(count == 1 && enters == 0);
    current = NULL;
    slider.value = 9;
    [target changed:slider];
    assert(count == 2 && bar.progress == 0 && enters == 1 && exits == 1 && !current);
    assert(nui_uikit_read_double(slider) == 9);
    current = owner;
    void *button = nui_uikit_button("Test", notify, &api);
    NUIMobileAction *buttonTarget = targetFor((__bridge UIButton *)button);
    [buttonTarget changed:nil];
    assert(count == 3);
    [buttonTarget changed:nil];
    assert(count == 4);
    nui_uikit_release(button);
    [buttonTarget changed:nil];
    assert(count == 4);
    nui_uikit_release((__bridge void *)slider);
    [target changed:slider];
    assert(count == 4);
    nui_uikit_release((__bridge void *)bar);
    for (UIView *view in views) nui_uikit_release((__bridge void *)view);
  }
  return 0;
}

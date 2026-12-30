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

static UIView *create(NSString *kind, NSString *value) {
  NSString *json = [NSString stringWithFormat:
    @"{\"kind\":\"%@\",\"title\":\"Test\",\"divisions\":5,\"pages\":4,\"min\":0,\"max\":10,\"step\":1,\"items\":[\"A\",\"B\"]}", kind];
  void *handle = nui_uikit_control(json.UTF8String, notify, &api);
  assert(handle);
  UIView *view = (__bridge UIView *)handle;
  nui_uikit_write(view, value.UTF8String);
  char *result = nui_uikit_read(view);
  assert([decode(result) isEqual:decode(value.UTF8String)]);
  free(result);
  double size[2];
  nui_uikit_measure(view, size);
  printf("%s %.0f × %.0f\n", kind.UTF8String, size[0], size[1]);
  assert(size[0] > 0 && size[1] > 0);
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
    nui_uikit_release(label);
    nui_uikit_release(glass);
    NSArray *views = @[
      create(@"radio", @"1"), create(@"list", @"1"), create(@"combo", @"\"Blue\""),
      create(@"toggleButton", @"true"), create(@"disclosure", @"false"),
      create(@"icon", @"\"star\""), create(@"action", @"\"Go\""), create(@"menu", @"1"),
      create(@"calendar", @"1767225600000"), create(@"level", @"0.75"),
      create(@"discrete", @"3"), create(@"selectable", @"\"Copy me\""),
      create(@"text", @"\"Hello\""), create(@"search", @"\"Moon\""),
      create(@"secure", @"\"abc\""), create(@"toggle", @"true"),
      create(@"stepper", @"4"), create(@"segments", @"1"),
      create(@"picker", @"1"), create(@"date", @"1767225600000"),
      create(@"checkbox", @"true"), create(@"rating", @"4"), create(@"pages", @"2"),
      create(@"color", @"1100550"), create(@"area", @"\"Testing\\n123\""),
      create(@"time", @"1767225600000"), create(@"datetime", @"1767225600000"),
      create(@"sidebar", @"1"), create(@"navigation", @"\"Library\""), create(@"tabs", @"1"),
      create(@"symbol", @"\"heart\""), create(@"activity", @"true"),
    ];
    for (NSString *purpose in @[@"username", @"email", @"phone", @"url", @"code", @"postal", @"givenName", @"countryName", @"addressCity", @"integer", @"decimal"]) {
      NSString *json = [NSString stringWithFormat:@"{\"kind\":\"text\",\"purpose\":\"%@\"}", purpose];
      void *handle = nui_uikit_control(json.UTF8String, notify, &api);
      UITextField *field = (__bridge UITextField *)handle;
      assert(field.textContentType.length || field.delegate);
      if (field.delegate) {
        assert(![field.delegate textField:field shouldChangeCharactersInRange:NSMakeRange(0, 0) replacementString:@"x"]);
        assert([field.delegate textField:field shouldChangeCharactersInRange:NSMakeRange(0, 0) replacementString:@"0."] == [purpose isEqual:@"decimal"]);
      }
      nui_uikit_release(handle);
    }
    UISlider *slider = (UISlider *)create(@"slider", @"5");
    UIProgressView *bar = (UIProgressView *)create(@"progress", @"0");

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
    char *value = nui_uikit_read(slider);
    assert([decode(value) doubleValue] == 9);
    free(value);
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

// Exercise the UIKit bridge on a Mac using the iOS support frameworks.
#import "../src/uikit.m"

static int count = 0;
static void notify(void) { count++; }

static UIView *create(NSString *kind, NSString *value) {
  NSString *json = [NSString stringWithFormat:
    @"{\"kind\":\"%@\",\"min\":0,\"max\":10,\"step\":1,\"items\":[\"A\",\"B\"]}", kind];
  void *handle = nui_uikit_control(json.UTF8String, notify);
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
    NSArray *views = @[
      create(@"text", @"\"Hello\""), create(@"search", @"\"Moon\""),
      create(@"secure", @"\"abc\""), create(@"toggle", @"true"),
      create(@"stepper", @"4"), create(@"segments", @"1"),
      create(@"picker", @"1"), create(@"date", @"1767225600000"),
      create(@"symbol", @"\"heart\""), create(@"activity", @"true"),
    ];
    UISlider *slider = (UISlider *)create(@"slider", @"5");
    UIProgressView *bar = (UIProgressView *)create(@"progress", @"0");

    slider.value = 8;
    // A command-line process lacks UIApplication's action dispatcher.
    // Check the installed target/action and invoke the same selector directly.
    NUIMobileAction *target = targetFor(slider);
    NSArray *selectors = [slider actionsForTarget:target forControlEvent:UIControlEventValueChanged];
    assert([selectors containsObject:@"changed:"]);
    [target changed:slider];
    // No isolate is installed in this standalone test. The fallback queues
    // at most one notification until the consumer has read the current value.
    slider.value = 9;
    [target changed:slider];
    assert(count == 1 && bar.progress == 0);
    char *value = nui_uikit_read(slider);
    assert([decode(value) doubleValue] == 9);
    free(value);
    [target changed:slider];
    assert(count == 2);
    void *button = nui_uikit_button("Test", notify);
    NUIMobileAction *buttonTarget = targetFor((__bridge UIButton *)button);
    [buttonTarget pressed:nil];
    [buttonTarget pressed:nil];
    assert(count == 4);
    nui_uikit_release(button);
    [buttonTarget pressed:nil];
    assert(count == 4);
    nui_uikit_release((__bridge void *)slider);
    [target changed:slider];
    assert(count == 4);
    nui_uikit_release((__bridge void *)bar);
    for (UIView *view in views) nui_uikit_release((__bridge void *)view);
  }
  return 0;
}

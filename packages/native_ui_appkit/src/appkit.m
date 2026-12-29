#import <AppKit/AppKit.h>

typedef void (*Action)(void);
typedef void (*Resize)(double, double);

// Yoga and UIKit both measure from the top left.
@interface NUIContainer : NSView
@end
@implementation NUIContainer
- (BOOL)isFlipped { return YES; }
@end

@interface NUIButton : NSButton
@property(nonatomic) Action callback;
@end
@implementation NUIButton
- (void)pressed:(id)sender {
  if (_callback) _callback();
}
@end

bool nui_appkit_main_thread(void) { return NSThread.isMainThread; }

void *nui_appkit_container(void) {
  return (__bridge_retained void *)[NUIContainer new];
}

void *nui_appkit_label(const char *text, double size) {
  NSTextField *label = [NSTextField labelWithString:@(text)];
  label.font = [NSFont systemFontOfSize:size];
  return (__bridge_retained void *)label;
}

void *nui_appkit_button(const char *title, Action action) {
  NUIButton *button = [NUIButton new];
  button.bezelStyle = NSBezelStyleRounded;
  button.title = @(title);
  button.target = button;
  button.action = @selector(pressed:);
  button.callback = action;
  return (__bridge_retained void *)button;
}

void nui_appkit_add(NSView *parent, NSView *child) { [parent addSubview:child]; }

void nui_appkit_text(NSView *view, const char *text) {
  if ([view isKindOfClass:NSButton.class])
    ((NSButton *)view).title = @(text);
  else
    ((NSTextField *)view).stringValue = @(text);
}

void nui_appkit_frame(NSView *view, double x, double y, double width, double height) {
  view.frame = NSMakeRect(x, y, width, height);
}

void nui_appkit_measure(NSView *view, double *out) {
  NSSize size = view.intrinsicContentSize;
  out[0] = MAX(0, ceil(size.width));
  out[1] = MAX(0, ceil(size.height));
}

void nui_appkit_press(NSButton *button) { [button performClick:nil]; }

void nui_appkit_release(void *handle) {
  NSView *view = (__bridge_transfer NSView *)handle;
  if ([view isKindOfClass:NUIButton.class]) ((NUIButton *)view).callback = NULL;
  [view removeFromSuperview];
}

@interface NUIWindow : NSWindow <NSWindowDelegate>
@property(nonatomic) Resize resized;
@property(nonatomic) Action closed;
@end
@implementation NUIWindow
- (void)windowDidResize:(NSNotification *)notification {
  NSSize size = self.contentView.bounds.size;
  if (_resized) _resized(size.width, size.height);
}
- (void)windowWillClose:(NSNotification *)notification {
  if (_closed) _closed();
}
@end

void *nui_appkit_window(NSView *root, const char *title, double width, double height,
                        Resize resized, Action closed) {
  NUIWindow *window = [[NUIWindow alloc]
      initWithContentRect:NSMakeRect(0, 0, width, height)
                styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                          NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable
                  backing:NSBackingStoreBuffered
                    defer:NO];
  window.releasedWhenClosed = NO;
  window.title = @(title);
  window.contentView = root;
  window.resized = resized;
  window.closed = closed;
  window.delegate = window;
  [window center];
  [window makeKeyAndOrderFront:nil];
  [NSApp activateIgnoringOtherApps:YES];
  resized(root.bounds.size.width, root.bounds.size.height);
  return (__bridge_retained void *)window;
}

void nui_appkit_resize(NSWindow *window, double width, double height) {
  [window setContentSize:NSMakeSize(width, height)];
}

void nui_appkit_close(void *handle) {
  NUIWindow *window = (__bridge_transfer NUIWindow *)handle;
  window.delegate = nil;
  window.resized = NULL;
  window.closed = NULL;
  if (window.visible) [window close];
  window.contentView = nil;
}

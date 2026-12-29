#import <AppKit/AppKit.h>

#import "nui_dispatch.h"
#import "controls.h"
typedef void (*Resize)(double, double);

// Yoga and UIKit both measure from the top left.
@interface NUIContainer : NSView
@property(nonatomic) NSInteger role;
@end
@implementation NUIContainer
- (BOOL)isFlipped { return YES; }
- (void)drawRect:(NSRect)dirty {
  if (_role == 1) {
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:NSInsetRect(self.bounds, 0.5, 0.5)
                                                        xRadius:12 yRadius:12];
    [NSColor.controlBackgroundColor setFill];
    [path fill];
    [NSColor.separatorColor setStroke];
    [path stroke];
  } else if (_role == 2) {
    [NSColor.separatorColor setFill];
    NSRectFill(self.bounds);
  } else if (_role == 3) {
    [[NSColor.controlAccentColor colorWithAlphaComponent:0.12] setFill];
    [[NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:10 yRadius:10] fill];
  }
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

void *nui_appkit_button(const char *title, Action action, void *api) {
  NUIAction *target = [NUIAction new];
  target.owner = nuiOwner(api);
  if (!target.owner.isolate) return NULL;
  target.callback = action;
  NSButton *button = [NSButton buttonWithTitle:@(title) target:target action:@selector(changed:)];
  objc_setAssociatedObject(button, &targetKey, target, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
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
  NSSize size = nuiSize(view);
  out[0] = MAX(0, ceil(size.width));
  out[1] = MAX(0, ceil(size.height));
}

void nui_appkit_press(NSButton *button) { [button performClick:nil]; }

void nui_appkit_release(void *handle) {
  NSView *view = (__bridge_transfer NSView *)handle;
  nuiDisconnect(view);
  [view removeFromSuperview];
}

@interface NUIWindow : NSWindow <NSWindowDelegate>
@property(nonatomic) NUIOwner owner;
@property(nonatomic) BOOL closing;
@property(nonatomic) Resize resized;
@property(nonatomic) Action closed;
@end
@implementation NUIWindow
- (void)windowDidResize:(NSNotification *)notification {
  [self reportSize];
}
- (void)reportSize {
  NSSize size = self.contentView.bounds.size;
  Resize resized = _resized;
  if (resized) nuiInvoke(_owner, ^{ resized(size.width, size.height); });
}
- (void)windowWillClose:(NSNotification *)notification {
  _closing = YES;
  Action closed = _closed;
  if (closed) nuiInvoke(_owner, ^{ closed(); });
}
@end

void *nui_appkit_window(NSView *root, const char *title, double width, double height,
                        Resize resized, Action closed, void *api) {
  NUIOwner owner = nuiOwner(api);
  if (!owner.isolate) return NULL;
  NUIWindow *window = [[NUIWindow alloc]
      initWithContentRect:NSMakeRect(0, 0, width, height)
                styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                          NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable
                  backing:NSBackingStoreBuffered
                    defer:NO];
  window.releasedWhenClosed = NO;
  window.title = @(title);
  window.contentView = root;
  window.owner = owner;
  window.resized = resized;
  window.closed = closed;
  window.delegate = window;
  [window center];
  [window makeKeyAndOrderFront:nil];
  [NSApp activateIgnoringOtherApps:YES];
  [window reportSize];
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
  if (window.visible && !window.closing) [window close];
  window.contentView = nil;
}

void nui_appkit_min_size(NSWindow *window, double width, double height) {
  window.contentMinSize = NSMakeSize(width, height);
}

void nui_appkit_style(NSView *view, NSInteger role) {
  if ([view isKindOfClass:NUIContainer.class]) {
    ((NUIContainer *)view).role = role + 1;
    view.needsDisplay = YES;
  } else if ([view isKindOfClass:NSTextField.class]) {
    NSTextField *label = (NSTextField *)view;
    CGFloat size = label.font.pointSize;
    if (role == 3) label.font = [NSFont systemFontOfSize:size weight:NSFontWeightSemibold];
    if (role == 4) label.textColor = NSColor.secondaryLabelColor;
    if (role == 5) label.font = [NSFont monospacedDigitSystemFontOfSize:size weight:NSFontWeightMedium];
  }
}

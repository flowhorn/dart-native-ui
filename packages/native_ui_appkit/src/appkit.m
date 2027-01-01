#import <AppKit/AppKit.h>

#import "nui_dispatch.h"
#import "controls.h"
typedef void (*Resize)(double, double);

// Yoga and UIKit both measure from the top left.
@interface NUIContainer : NSView
@property(nonatomic) NSInteger role;
@property(nonatomic, weak) NSView *effectContent;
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

void *nui_appkit_glass(double cornerRadius) {
  NUIContainer *wrapper = [NUIContainer new];
  NUIContainer *content = [NUIContainer new];
  NSView *effect;
  if (@available(macOS 26.0, *)) {
    NSGlassEffectView *glass = [NSGlassEffectView new];
    glass.cornerRadius = cornerRadius;
    glass.contentView = content;
    effect = glass;
  } else {
    NSVisualEffectView *blur = [NSVisualEffectView new];
    blur.blendingMode = NSVisualEffectBlendingModeWithinWindow;
    blur.material = NSVisualEffectMaterialPopover;
    blur.wantsLayer = YES;
    blur.layer.cornerRadius = cornerRadius;
    blur.layer.masksToBounds = YES;
    [blur addSubview:content];
    effect = blur;
  }
  content.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
  effect.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
  [wrapper addSubview:effect];
  wrapper.effectContent = content;
  return (__bridge_retained void *)wrapper;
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

void nui_appkit_add(NUIContainer *parent, NSView *child) {
  NSView *content = [parent isKindOfClass:NUIContainer.class] ? parent.effectContent : nil;
  [(content ?: parent) addSubview:child];
}

void nui_appkit_move_before(NSView *child, NSView *reference) {
  NSView *parent = child.superview;
  NSMutableArray *order = [parent.subviews mutableCopy];
  [order removeObjectIdenticalTo:child];
  NSUInteger index = reference ? [order indexOfObjectIdenticalTo:reference] : order.count;
  [order insertObject:child atIndex:index];
  parent.subviews = order;
}

void nui_appkit_text(NSView *view, const char *text) {
  if ([view isKindOfClass:NSButton.class])
    ((NSButton *)view).title = @(text);
  else
    ((NSTextField *)view).stringValue = @(text);
}

void nui_appkit_frame(NSView *view, double x, double y, double width, double height) {
  if ([view isKindOfClass:NUIContainer.class]) view.hidden = width == 0 || height == 0;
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

@interface NUIDetail : NSView
@end

@interface NUIWindow : NSWindow <NSWindowDelegate, NSToolbarDelegate>
@property(nonatomic, weak) NUIDetail *detail;
- (void)reportSize;
@property(nonatomic) NUIOwner owner;
@property(nonatomic) BOOL closing;
@property(nonatomic) Resize resized;
@property(nonatomic) Action closed;
@end
@implementation NUIDetail
- (void)layout {
  [super layout];
  // The split divider moves independently of the window frame.
  [(NUIWindow *)self.window reportSize];
}
@end

@implementation NUIWindow
- (NSArray *)toolbarDefaultItemIdentifiers:(NSToolbar *)toolbar {
  return @[@"NativeUIToggleSidebar", NSToolbarSidebarTrackingSeparatorItemIdentifier,
           NSToolbarFlexibleSpaceItemIdentifier];
}
- (NSToolbarItem *)toolbar:(NSToolbar *)toolbar itemForItemIdentifier:(NSString *)identifier
  willBeInsertedIntoToolbar:(BOOL)inserted {
  if (![identifier isEqual:@"NativeUIToggleSidebar"]) return nil;
  NSToolbarItem *item = [[NSToolbarItem alloc] initWithItemIdentifier:identifier];
  item.label = @"Toggle Sidebar";
  item.image = [NSImage imageWithSystemSymbolName:@"sidebar.left" accessibilityDescription:item.label];
  item.target = self.contentViewController;
  item.action = @selector(toggleSidebar:);
  return item;
}
- (NSArray *)toolbarAllowedItemIdentifiers:(NSToolbar *)toolbar {
  return [self toolbarDefaultItemIdentifiers:toolbar];
}
- (void)windowDidResize:(NSNotification *)notification {
  [self reportSize];
}
- (void)reportSize {
  NSSize size = _detail ? _detail.safeAreaRect.size : self.contentView.bounds.size;
  if (size.width <= 0 || size.height <= 0) return;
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
                        Resize resized, Action closed, void *api, NSView *sidebar) {
  NUIOwner owner = nuiOwner(api);
  if (!owner.isolate) return NULL;
  NUIWindow *window = [[NUIWindow alloc]
      initWithContentRect:NSMakeRect(0, 0, width, height)
                styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                          NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable |
                          (sidebar ? NSWindowStyleMaskFullSizeContentView : 0)
                  backing:NSBackingStoreBuffered
                    defer:NO];
  window.releasedWhenClosed = NO;
  window.title = @(title);
  if (sidebar) {
    NSSplitViewController *split = [NSSplitViewController new];
    split.splitView.vertical = YES;
    NSViewController *source = [NSViewController new];
    sidebar.frame = NSMakeRect(0, 0, 184, height);
    source.view = sidebar;
    NSSplitViewItem *side = [NSSplitViewItem sidebarWithViewController:source];
    side.minimumThickness = 160;
    side.maximumThickness = 220;
    side.canCollapse = YES;
    side.allowsFullHeightLayout = YES;
    [split addSplitViewItem:side];

    NSViewController *content = [NSViewController new];
    NUIDetail *detail = [[NUIDetail alloc] initWithFrame:NSMakeRect(0, 0, width - 184, height)];
    [detail addSubview:root];
    window.detail = detail;
    content.view = detail;
    [split addSplitViewItem:[NSSplitViewItem splitViewItemWithViewController:content]];
    split.view.frame = window.contentView.bounds;
    window.contentViewController = split;
    NSToolbar *toolbar = [[NSToolbar alloc] initWithIdentifier:@"NativeUI"];
    toolbar.delegate = window;
    toolbar.displayMode = NSToolbarDisplayModeIconOnly;
    window.toolbarStyle = NSWindowToolbarStyleUnified;
    window.toolbar = toolbar;
  } else {
    window.contentView = root;
  }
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
  window.contentViewController = nil;
  window.contentView = nil;
}

void nui_appkit_min_size(NSWindow *window, double width, double height) {
  window.contentMinSize = NSMakeSize(width, height);
}

void nui_appkit_style(NSView *view, NSInteger role) {
  if ([view isKindOfClass:NUIContainer.class]) {
    ((NUIContainer *)view).role = role + 1;
    view.needsDisplay = YES;
  } else if ([view isKindOfClass:NSButton.class] && role == 6) {
    if (@available(macOS 26.0, *)) ((NSButton *)view).bezelStyle = NSBezelStyleGlass;
  } else if ([view isKindOfClass:NSTextField.class]) {
    NSTextField *label = (NSTextField *)view;
    CGFloat size = label.font.pointSize;
    if (role == 3) label.font = [NSFont systemFontOfSize:size weight:NSFontWeightSemibold];
    if (role == 4) label.textColor = NSColor.secondaryLabelColor;
    if (role == 5) label.font = [NSFont monospacedDigitSystemFontOfSize:size weight:NSFontWeightMedium];
  }
}

// A field editor belongs to the window. Its delegate identifies the keyed
// control. A multiline text view lives inside its own scroll view.
void *nui_appkit_editing_view(NUIWindow *window) {
  NSTextView *editor = (NSTextView *)window.firstResponder;
  if (![editor isKindOfClass:NSTextView.class]) return NULL;
  return (__bridge void *)(editor.isFieldEditor ? (id)editor.delegate : editor.enclosingScrollView);
}

// Keep the window, toolbar, split position and sidebar alive across Dart builds.
void nui_appkit_replace_root(NUIWindow *window, NSView *previous, NSView *next, NSView *focus) {
  NSTextView *editor = (NSTextView *)window.firstResponder;
  NSRange range = focus && [editor isKindOfClass:NSTextView.class] ? editor.selectedRange : NSMakeRange(0, 0);
  if (window.detail) [window.detail replaceSubview:previous with:next];
  else window.contentView = next;
  if (!focus || focus.hiddenOrHasHiddenAncestor) return;
  if ([focus isKindOfClass:NSScrollView.class]) focus = ((NSScrollView *)focus).documentView;
  if (![window makeFirstResponder:focus]) return;
  editor = (NSTextView *)window.firstResponder;
  if (![editor isKindOfClass:NSTextView.class]) return;
  range.location = MIN(range.location, editor.string.length);
  range.length = MIN(range.length, editor.string.length - range.location);
  editor.selectedRange = range;
  [editor scrollRangeToVisible:range];
}

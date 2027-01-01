#import <AppKit/AppKit.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>

#import "nui_dispatch.h"

// Keep in step with MetalEventData in bindings.dart.
typedef struct {
  int32_t kind;
  int32_t button;
  int32_t clicks;
  int32_t modifiers;
  double x, y, dx, dy;
  double scale;
  bool precise, began;
  // Borrowed for the call. UTF-16 key characters, or file paths each ended by a NUL.
  const unichar *text;
  intptr_t length;
} NUIMetalEvent;

enum { NUIResize, NUIDown, NUIDrag, NUIUp, NUIScroll, NUIMagnify, NUIKey, NUIDrop };

typedef bool (*MetalCallback)(const NUIMetalEvent *);

@interface NUIMetalView : NSView
@property(nonatomic) MetalCallback callback;
@property(nonatomic) NUIOwner owner;
@property(nonatomic) BOOL keys;
@property(nonatomic) CGSize reported;
@property(nonatomic) CGFloat reportedScale;
@end

@implementation NUIMetalView
- (CALayer *)makeBackingLayer {
  CAMetalLayer *layer = [CAMetalLayer layer];
  layer.pixelFormat = MTLPixelFormatBGRA8Unorm;
  layer.framebufferOnly = YES;
  return layer;
}
- (BOOL)isFlipped { return YES; }
- (BOOL)isOpaque { return YES; }
- (BOOL)wantsUpdateLayer { return YES; }
- (BOOL)acceptsFirstResponder { return _keys; }
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }

- (bool)send:(NUIMetalEvent)event {
  MetalCallback callback = _callback;
  if (!callback) return false;
  __block bool handled = false;
  nuiInvoke(_owner, ^{ handled = callback(&event); });
  return handled;
}

// Match the drawable to the view in pixels. Report each change once.
- (void)fit {
  CGFloat scale = self.window.backingScaleFactor;
  NSSize size = self.bounds.size;
  if (!scale || size.width <= 0 || size.height <= 0) return;
  if (CGSizeEqualToSize(size, _reported) && scale == _reportedScale) return;
  _reported = size;
  _reportedScale = scale;
  CAMetalLayer *layer = (CAMetalLayer *)self.layer;
  layer.contentsScale = scale;
  layer.drawableSize = CGSizeMake(MAX(1, round(size.width * scale)), MAX(1, round(size.height * scale)));
  [self send:(NUIMetalEvent){.kind = NUIResize, .x = size.width, .y = size.height, .scale = scale}];
}
- (void)setFrameSize:(NSSize)size { [super setFrameSize:size]; [self fit]; }
- (void)viewDidMoveToWindow { [super viewDidMoveToWindow]; [self fit]; }
- (void)viewDidChangeBackingProperties { [super viewDidChangeBackingProperties]; [self fit]; }

- (NUIMetalEvent)event:(int32_t)kind at:(NSPoint)window flags:(NSEventModifierFlags)flags {
  NSPoint p = [self convertPoint:window fromView:nil];
  int32_t modifiers = (flags & NSEventModifierFlagShift ? 1 : 0) | (flags & NSEventModifierFlagControl ? 2 : 0) |
      (flags & NSEventModifierFlagOption ? 4 : 0) | (flags & NSEventModifierFlagCommand ? 8 : 0);
  return (NUIMetalEvent){.kind = kind, .x = p.x, .y = p.y, .modifiers = modifiers};
}
- (void)pointer:(NSEvent *)event kind:(int32_t)kind {
  NUIMetalEvent out = [self event:kind at:event.locationInWindow flags:event.modifierFlags];
  out.button = (int32_t)event.buttonNumber;
  if (kind == NUIDrag) {
    out.dx = event.deltaX;
    out.dy = event.deltaY;
  } else {
    out.clicks = (int32_t)event.clickCount;
  }
  [self send:out];
}
- (void)mouseDown:(NSEvent *)e { [self pointer:e kind:NUIDown]; }
- (void)mouseDragged:(NSEvent *)e { [self pointer:e kind:NUIDrag]; }
- (void)mouseUp:(NSEvent *)e { [self pointer:e kind:NUIUp]; }
- (void)rightMouseDown:(NSEvent *)e { [self pointer:e kind:NUIDown]; }
- (void)rightMouseDragged:(NSEvent *)e { [self pointer:e kind:NUIDrag]; }
- (void)rightMouseUp:(NSEvent *)e { [self pointer:e kind:NUIUp]; }
- (void)otherMouseDown:(NSEvent *)e { [self pointer:e kind:NUIDown]; }
- (void)otherMouseDragged:(NSEvent *)e { [self pointer:e kind:NUIDrag]; }
- (void)otherMouseUp:(NSEvent *)e { [self pointer:e kind:NUIUp]; }

- (void)scrollWheel:(NSEvent *)e {
  NUIMetalEvent out = [self event:NUIScroll at:e.locationInWindow flags:e.modifierFlags];
  out.dx = e.scrollingDeltaX;
  out.dy = e.scrollingDeltaY;
  out.precise = e.hasPreciseScrollingDeltas;
  out.began = e.phase == NSEventPhaseBegan;
  if (![self send:out]) [super scrollWheel:e];
}
- (void)magnifyWithEvent:(NSEvent *)e {
  NUIMetalEvent out = [self event:NUIMagnify at:e.locationInWindow flags:e.modifierFlags];
  out.scale = 1 + e.magnification;
  if (![self send:out]) [super magnifyWithEvent:e];
}
- (void)keyDown:(NSEvent *)e {
  NSString *text = e.charactersIgnoringModifiers;
  NSMutableData *data = [NSMutableData dataWithLength:MAX(1, text.length) * sizeof(unichar)];
  [text getCharacters:data.mutableBytes range:NSMakeRange(0, text.length)];
  NUIMetalEvent out = [self event:NUIKey at:e.locationInWindow flags:e.modifierFlags];
  out.text = data.bytes;
  out.length = text.length;
  out.began = !e.ARepeat;
  if (![self send:out]) [super keyDown:e];
}

- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)info {
  return [info.draggingPasteboard canReadObjectForClasses:@[NSURL.class]
      options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}] ? NSDragOperationCopy : NSDragOperationNone;
}
- (BOOL)performDragOperation:(id<NSDraggingInfo>)info {
  NSArray<NSURL *> *urls = [info.draggingPasteboard readObjectsForClasses:@[NSURL.class]
      options:@{NSPasteboardURLReadingFileURLsOnlyKey: @YES}];
  if (!urls.count) return NO;
  NSMutableString *paths = [NSMutableString new];
  for (NSURL *url in urls) [paths appendFormat:@"%@%C", url.path, (unichar)0];
  NSMutableData *data = [NSMutableData dataWithLength:paths.length * sizeof(unichar)];
  [paths getCharacters:data.mutableBytes range:NSMakeRange(0, paths.length)];
  NUIMetalEvent out = [self event:NUIDrop at:info.draggingLocation flags:0];
  out.text = data.bytes;
  out.length = paths.length;
  return [self send:out];
}
@end

void *nui_appkit_metal_view(MetalCallback callback, bool keys, bool drops, void *api) {
  NUIOwner owner = nuiOwner(api);
  if (!owner.isolate) return NULL;
  NUIMetalView *view = [[NUIMetalView alloc] initWithFrame:NSZeroRect];
  view.owner = owner;
  view.callback = callback;
  view.keys = keys;
  view.wantsLayer = YES;
  view.layerContentsRedrawPolicy = NSViewLayerContentsRedrawNever;
  if (drops) [view registerForDraggedTypes:@[NSPasteboardTypeFileURL]];
  return (__bridge_retained void *)view;
}

// Borrowed CAMetalLayer, alive as long as the view.
void *nui_appkit_metal_layer(NUIMetalView *view) { return (__bridge void *)view.layer; }

// Drop the Dart callback and the creator's reference. A host tree may still
// hold the view for the rest of its own teardown.
void nui_appkit_metal_dispose(void *handle) {
  NUIMetalView *view = (__bridge_transfer NUIMetalView *)handle;
  view.callback = NULL;
}

bool nui_appkit_focus(NSView *view) { return [view.window makeFirstResponder:view]; }

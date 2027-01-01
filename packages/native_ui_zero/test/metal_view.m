#import <AppKit/AppKit.h>
#import <Metal/Metal.h>
#import <QuartzCore/CAMetalLayer.h>

// Only what the view reads from a drag.
@interface TestDrag : NSObject
@property(nonatomic, strong) NSPasteboard *draggingPasteboard;
@property(nonatomic) NSPoint draggingLocation;
@end
@implementation TestDrag
@end

// Send input at (20, 30) in the view, as AppKit would.
void sendInput(NSView *view) {
  NSWindow *window = view.window;
  NSPoint p = [view convertPoint:NSMakePoint(20, 30) toView:nil];
  NSEvent *(^mouse)(NSEventType, NSInteger) = ^(NSEventType type, NSInteger clicks) {
    return [NSEvent mouseEventWithType:type location:p modifierFlags:NSEventModifierFlagShift
                             timestamp:0 windowNumber:window.windowNumber context:nil
                           eventNumber:0 clickCount:clicks pressure:1];
  };
  [view mouseDown:mouse(NSEventTypeLeftMouseDown, 2)];
  CGEventRef drag = CGEventCreateCopy(mouse(NSEventTypeLeftMouseDragged, 1).CGEvent);
  CGEventSetIntegerValueField(drag, kCGMouseEventDeltaX, 7);
  CGEventSetIntegerValueField(drag, kCGMouseEventDeltaY, -4);
  [view mouseDragged:[NSEvent eventWithCGEvent:drag]];
  CFRelease(drag);
  [view mouseUp:mouse(NSEventTypeLeftMouseUp, 1)];

  CGEventRef wheel = CGEventCreateScrollWheelEvent(NULL, kCGScrollEventUnitLine, 1, -3);
  [view scrollWheel:[NSEvent eventWithCGEvent:wheel]];
  CFRelease(wheel);

  unichar up = NSUpArrowFunctionKey;
  NSString *key = [NSString stringWithCharacters:&up length:1];
  [view keyDown:[NSEvent keyEventWithType:NSEventTypeKeyDown location:p modifierFlags:0 timestamp:0
                             windowNumber:window.windowNumber context:nil characters:key
              charactersIgnoringModifiers:key isARepeat:NO keyCode:126]];

  NSPasteboard *board = [NSPasteboard pasteboardWithUniqueName];
  [board writeObjects:@[[NSURL fileURLWithPath:@"/tmp/Zo 🌲.txt"], [NSURL fileURLWithPath:@"/usr"]]];
  TestDrag *info = [TestDrag new];
  info.draggingPasteboard = board;
  info.draggingLocation = p;
  if ([view draggingEntered:(id)info] == NSDragOperationCopy) [view performDragOperation:(id)info];
  [board releaseGlobally];
}

// Clear and present one drawable. Returns its width and height in pixels.
bool present(void *handle, double *size) {
  CAMetalLayer *layer = (__bridge CAMetalLayer *)handle;
  layer.device = MTLCreateSystemDefaultDevice();
  id<CAMetalDrawable> drawable = [layer nextDrawable];
  if (!drawable) return false;
  size[0] = drawable.texture.width;
  size[1] = drawable.texture.height;
  MTLRenderPassDescriptor *pass = [MTLRenderPassDescriptor renderPassDescriptor];
  pass.colorAttachments[0].texture = drawable.texture;
  pass.colorAttachments[0].loadAction = MTLLoadActionClear;
  pass.colorAttachments[0].clearColor = MTLClearColorMake(0.1, 0.4, 0.8, 1);
  id<MTLCommandBuffer> commands = [[layer.device newCommandQueue] commandBuffer];
  [[commands renderCommandEncoderWithDescriptor:pass] endEncoding];
  [commands presentDrawable:drawable];
  [commands commit];
  [commands waitUntilCompleted];
  return commands.status == MTLCommandBufferStatusCompleted;
}

#import <AppKit/AppKit.h>
#import <FlutterMacOS/FlutterMacOS.h>

static int result = EXIT_FAILURE;

// Shut the engine down after the callback returns to the main event loop.
void NativeUIFinish(int status) {
  dispatch_async(dispatch_get_main_queue(), ^{
    result = status;
    [NSApp stop:nil];
    NSEvent *event = [NSEvent otherEventWithType:NSEventTypeApplicationDefined
                                        location:NSZeroPoint modifierFlags:0
                                       timestamp:0 windowNumber:0 context:nil
                                         subtype:0 data1:0 data2:0];
    [NSApp postEvent:event atStart:YES];
  });
}

@interface ZeroHost : NSObject <NSApplicationDelegate>
@property(nonatomic, strong) FlutterEngine *engine;
@end

@implementation ZeroHost
- (void)applicationDidFinishLaunching:(NSNotification *)notification {
  self.engine = [[FlutterEngine alloc] initWithName:@"NativeUI" project:nil];
  if (![self.engine runWithEntrypoint:nil]) {
    NSLog(@"Flutter Zero startup failed");
    NativeUIFinish(EXIT_FAILURE);
  }
}

- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)sender {
  // Give the Dart window owner the same close notification as the red button.
  if (!sender.windows.count) return NSTerminateNow;
  for (NSWindow *window in sender.windows) {
    if (window.canBecomeMainWindow) [window close];
  }
  return NSTerminateCancel;
}
@end

int main(void) {
  @autoreleasepool {
    [NSApplication sharedApplication];
    [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    ZeroHost *host = [ZeroHost new];
    NSApp.delegate = host;
    NSMenu *bar = [NSMenu new];
    NSMenuItem *item = [NSMenuItem new];
    [bar addItem:item];
    item.submenu = [NSMenu new];
    [item.submenu addItemWithTitle:@"Close Window" action:@selector(performClose:) keyEquivalent:@"w"];
    [item.submenu addItemWithTitle:@"Quit Native UI" action:@selector(terminate:) keyEquivalent:@"q"];
    NSMenuItem *edit = [NSMenuItem new];
    [bar addItem:edit];
    edit.submenu = [[NSMenu alloc] initWithTitle:@"Edit"];
    [edit.submenu addItemWithTitle:@"Undo" action:@selector(undo:) keyEquivalent:@"z"];
    [edit.submenu addItemWithTitle:@"Cut" action:@selector(cut:) keyEquivalent:@"x"];
    [edit.submenu addItemWithTitle:@"Copy" action:@selector(copy:) keyEquivalent:@"c"];
    [edit.submenu addItemWithTitle:@"Paste" action:@selector(paste:) keyEquivalent:@"v"];
    [edit.submenu addItemWithTitle:@"Select All" action:@selector(selectAll:) keyEquivalent:@"a"];
    NSApp.mainMenu = bar;
    [NSApp run];
    [host.engine shutDownEngine];
    NSApp.delegate = nil;
  }
  return result;
}

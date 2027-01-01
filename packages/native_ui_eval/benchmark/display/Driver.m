#import "Driver.h"
#import <QuartzCore/QuartzCore.h>
#import <libproc.h>
#import <sys/resource.h>

static void fail(const char *message) {
  fprintf(stderr, "%s\n", message);
  exit(1);
}

static NSScrollView *viewport;

void showPage(NSView *container, NSView *page, bool scroll) {
  viewport.documentView = nil;
  viewport = nil;
  [page removeFromSuperview];
  if (scroll) {
    viewport = [[NSScrollView alloc] initWithFrame:NSMakeRect(0, 0, 620, 400)];
    viewport.drawsBackground = NO;
    viewport.documentView = page;
    container.subviews = @[viewport];
  } else {
    container.subviews = @[page];
  }
}

void movePage(double offset) {
  [viewport.contentView scrollToPoint:NSMakePoint(0, offset)];
  [viewport reflectScrolledClipView:viewport.contentView];
}

static void usage(void) {
  struct rusage_info_v4 stats;
  if (proc_pid_rusage(getpid(), RUSAGE_INFO_V4, (rusage_info_t *)&stats)) fail("Could not read the process footprint");
  struct rusage cpu;
  if (getrusage(RUSAGE_SELF, &cpu)) fail("Could not read CPU usage");
  printf("usage %.9f %.9f %llu\n", CACurrentMediaTime(),
         cpu.ru_utime.tv_sec + cpu.ru_stime.tv_sec +
         1e-6 * (cpu.ru_utime.tv_usec + cpu.ru_stime.tv_usec), stats.ri_phys_footprint);
}

@interface DisplayDriver : NSObject {
  NSWindow *window;
  NSRect originalFrame;
  CADisplayLink *link;
  DisplayStep update;
  int phase, hz, duration, count;
  double start, nextSample;
  BOOL measuring, inputOnly;
}
@end

@implementation DisplayDriver
- (void)beginPhase {
  measuring = NO;
  if (inputOnly) phase = 2;
  count = 0;
  update(phase, -1);
  link = [window.contentView displayLinkWithTarget:self selector:@selector(tick:)];
  link.preferredFrameRateRange = CAFrameRateRangeMake(hz, hz, hz);
  start = CACurrentMediaTime() + 1;
  [link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
  if (phase == 2) [self postKey];
}

- (void)postKey {
  // Irregular spacing avoids always landing at the same point in vsync.
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (201 + count % 7 * 3) * NSEC_PER_MSEC),
                 dispatch_get_main_queue(), ^{
    double now = CACurrentMediaTime();
    if (self->phase != 2 || now >= self->start + self->duration - .15) return;
    NSEvent *event = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint
        modifierFlags:0 timestamp:now windowNumber:self->window.windowNumber context:nil
        characters:@" " charactersIgnoringModifiers:@" " isARepeat:NO keyCode:49];
    [NSApp postEvent:event atStart:NO];
    [self postKey];
  });
}

- (void)tick:(CADisplayLink *)sender {
  double now = CACurrentMediaTime();
  if (!NSEqualRects(window.frame, originalFrame)) fail("Benchmark window moved or resized");
  if (!(window.occlusionState & NSWindowOcclusionStateVisible)) {
    fail("Keep the display benchmark window visible for the duration of the test");
  }
  if (!measuring && now >= start) {
    measuring = YES;
    start = now;
    nextSample = now;
    printf("start %d %d %.9f\n", hz, phase, now);
  }
  if (measuring && now >= start + duration) {
    usage();
    printf("end %.9f\n", now);
    [sender invalidate];
    if (++phase == 3) {
      if (hz == 120 || window.screen.maximumFramesPerSecond < 120) {
        fflush(stdout);
        exit(0);
      }
      phase = 0;
      hz = 120;
    }
    [self beginPhase];
    return;
  }
  if (measuring) {
    if (now >= nextSample) {
      usage();
      nextSample += .1;
    }
    printf("tick %.9f %.9f\n", now, sender.targetTimestamp);
  }
  if (phase < 2) {
    int index = (int)llround((sender.targetTimestamp - start + 2) * 120);
    update(phase, index);
  }
}

- (void)run:(NSView *)container callback:(DisplayStep)step {
  update = step;
  inputOnly = [NSProcessInfo.processInfo.environment[@"EVAL_INPUT_ONLY"] boolValue];
  hz = 60;
  duration = MAX(2, [NSProcessInfo.processInfo.environment[@"EVAL_SECONDS"] intValue]);
  window = container.window ?: NSApp.mainWindow;
  if (!window) {
    for (NSWindow *candidate in NSApp.windows) {
      if (candidate.contentViewController && candidate.canBecomeMainWindow) {
        window = candidate;
        break;
      }
    }
  }
  if (!window) fail("Missing application window");
  window.styleMask &= ~NSWindowStyleMaskResizable;
  [window setContentSize:NSMakeSize(1288, 500)];
  [window center];
  originalFrame = window.frame;
  [window makeKeyAndOrderFront:nil];
  [NSApp activate];
  window.title = @"Native UI display benchmark";
  [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskKeyDown handler:^NSEvent *(NSEvent *e) {
    if (self->phase != 2 || e.window != self->window || e.keyCode != 49) return e;
    const double dispatched = CACurrentMediaTime();
    self->update(2, self->count++);
    const double returned = CACurrentMediaTime();
    if (self->measuring) printf("input %.9f %.9f %.9f\n", e.timestamp, dispatched, returned);
    return nil;
  }];
  printf("ready %d %ld %ld\n", getpid(), (long)window.windowNumber,
         (long)window.screen.maximumFramesPerSecond);
  if (inputOnly) puts("input-only");
  fflush(stdout);
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
    [self beginPhase];
  });
}
@end

void runDisplay(NSView *container, DisplayStep step) {
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
    [[DisplayDriver new] run:container callback:step];
  });
}

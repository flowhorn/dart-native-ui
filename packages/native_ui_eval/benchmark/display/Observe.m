#import <ScreenCaptureKit/ScreenCaptureKit.h>
#import <mach/mach_time.h>

// WindowServer timestamps, independent of the app's display link and run loop.
// Only sample this process's target window. Never write image data to disk.
@interface Observer : NSObject <SCStreamOutput, SCStreamDelegate>
@end

static double seconds(uint64_t ticks) {
  mach_timebase_info_data_t info;
  mach_timebase_info(&info);
  return ticks * (1e-9 * info.numer / info.denom);
}

static uint64_t hashRegion(CVPixelBufferRef buffer, int x, int y, int w, int h) {
  uint64_t hash = 14695981039346656037ULL;
  size_t stride = CVPixelBufferGetBytesPerRow(buffer);
  for (int j = y; j < y+h; j += 3) {
    uint32_t *p = CVPixelBufferGetBaseAddress(buffer) + j * stride;
    for (int i = x; i < x+w; i += 3) hash = (hash ^ p[i]) * 1099511628211ULL;
  }
  return hash;
}

@implementation Observer
- (void)stream:(SCStream *)stream didStopWithError:(NSError *)error {
  NSLog(@"Stream stopped: %@", error);
  exit(1);
}

- (void)stream:(SCStream *)stream didOutputSampleBuffer:(CMSampleBufferRef)sample
        ofType:(SCStreamOutputType)type {
  NSArray *attachments = (__bridge NSArray *)CMSampleBufferGetSampleAttachmentsArray(sample, false);
  NSDictionary *frame = attachments.firstObject;
  NSNumber *time = frame[SCStreamFrameInfoDisplayTime];
  if (!time || [frame[SCStreamFrameInfoStatus] intValue] != SCFrameStatusComplete) return;
  CVPixelBufferRef buffer = CMSampleBufferGetImageBuffer(sample);
  if (!buffer || CVPixelBufferGetWidth(buffer) != 1288 || CVPixelBufferGetHeight(buffer) < 500) abort();
  CVPixelBufferLockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly);
  int y = (int)CVPixelBufferGetHeight(buffer) - 500;
  // Animation changes the monitor panel, scroll changes the stacked page,
  // and a space key switches the status text in the footer.
  printf("%.9f %llx %llx %llx\n", seconds(time.unsignedLongLongValue),
      hashRegion(buffer, 530, y+90, 330, 42), hashRegion(buffer, 30, y+5, 150, 385),
      hashRegion(buffer, 22, y+444, 228, 32));
  CVPixelBufferUnlockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly);
}
@end

static SCStream *stream;
static Observer *observer;

int main(int argc, char **argv) {
  if (argc != 3 || !CGPreflightScreenCaptureAccess()) {
    fprintf(stderr, "Window observation needs macOS Screen Recording permission.\n");
    return 1;
  }
  int pid = atoi(argv[1]), number = atoi(argv[2]);
  setlinebuf(stdout);
  [SCShareableContent getShareableContentExcludingDesktopWindows:YES onScreenWindowsOnly:YES
      completionHandler:^(SCShareableContent *content, NSError *error) {
    for (SCWindow *window in content.windows) {
      if (window.windowID != number || window.owningApplication.processID != pid) continue;
      for (SCDisplay *screen in content.displays) {
        if (!CGRectContainsRect(screen.frame, window.frame)) continue;
        SCContentFilter *filter = [[SCContentFilter alloc] initWithDisplay:screen
                                                        includingWindows:@[window]];
        SCStreamConfiguration *config = [SCStreamConfiguration new];
        config.sourceRect = CGRectOffset(window.frame, -screen.frame.origin.x, -screen.frame.origin.y);
        config.width = window.frame.size.width;
        config.height = window.frame.size.height;
        config.minimumFrameInterval = kCMTimeZero;
        config.showsCursor = NO;
        config.pixelFormat = kCVPixelFormatType_32BGRA;
        config.queueDepth = 6;
        observer = [Observer new];
        stream = [[SCStream alloc] initWithFilter:filter configuration:config delegate:observer];
        NSError *problem;
        if (![stream addStreamOutput:observer type:SCStreamOutputTypeScreen
             sampleHandlerQueue:dispatch_queue_create("frame", NULL) error:&problem]) {
          NSLog(@"%@", problem);
          exit(1);
        }
        [stream startCaptureWithCompletionHandler:^(NSError *err) {
          if (err) { NSLog(@"%@",err); exit(1); }
        }];
        return;
      }
    }
    NSLog(@"Expected a visible benchmark window on one display. %@", error);
    exit(1);
  }];
  dispatch_main();
}

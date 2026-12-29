#pragma once

#import <Foundation/Foundation.h>
#include "dart_api_dl.h"

typedef void (*Action)(void);

typedef struct {
  Dart_Isolate isolate;
  Dart_Port port;
} NUIOwner;

// Capture the owner during registration, while Dart is on the stack. A
// main-thread isolate must also be enterable between engine tasks.
static NUIOwner nuiOwner(void *api) {
  if (!api || !NSThread.isMainThread) return (NUIOwner){0};
  static dispatch_once_t once;
  static bool available;
  dispatch_once(&once, ^{
    available = Dart_InitializeApiDL(api) == 0 && Dart_CurrentIsolate_DL &&
        Dart_GetMainPortId_DL && Dart_GetCurrentThreadOwnsIsolate_DL &&
        Dart_EnterIsolate_DL && Dart_ExitIsolate_DL;
  });
  if (!available) return (NUIOwner){0};
  Dart_Isolate isolate = Dart_CurrentIsolate_DL();
  if (!isolate) return (NUIOwner){0};
  Dart_Port port = Dart_GetMainPortId_DL();
  if (!Dart_GetCurrentThreadOwnsIsolate_DL(port)) return (NUIOwner){0};
  return (NUIOwner){isolate, port};
}

// Nested actions can already be in Dart. Only exit an isolate we entered.
static void nuiInvoke(NUIOwner owner, void (^callback)(void)) {
  if (!NSThread.isMainThread || !owner.isolate) {
    NSLog(@"native_ui: synchronous callback requires the main thread and its Dart isolate");
    return;
  }
  Dart_Isolate current = Dart_CurrentIsolate_DL();
  if (current == owner.isolate) {
    callback();
    return;
  }
  if (current || !Dart_GetCurrentThreadOwnsIsolate_DL(owner.port)) {
    NSLog(@"native_ui: cannot enter the registered Dart isolate on this thread");
    return;
  }
  Dart_EnterIsolate_DL(owner.isolate);
  @try {
    callback();
  } @finally {
    Dart_ExitIsolate_DL();
  }
}

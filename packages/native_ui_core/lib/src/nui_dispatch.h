#pragma once

#import <Foundation/Foundation.h>
#include "dart_api_dl.h"

typedef void (*Action)(void);

typedef struct {
  Dart_Isolate isolate;
  Dart_Port port;
  Action invoke;
} NUIDispatch;

// Capture the creating isolate inside a normal Dart FFI call. Each bridge links
// the Dart SDK's DL shim. Older engines can still use the listener callback.
static NUIDispatch nuiDispatch(void *api, Action invoke) {
  static dispatch_once_t once;
  static bool available;
  dispatch_once(&once, ^{
    available = Dart_InitializeApiDL(api) == 0 && Dart_CurrentIsolate_DL &&
        Dart_GetMainPortId_DL && Dart_GetCurrentThreadOwnsIsolate_DL &&
        Dart_EnterIsolate_DL && Dart_ExitIsolate_DL;
  });
  if (!available) return (NUIDispatch){0};
  return (NUIDispatch){Dart_CurrentIsolate_DL(), Dart_GetMainPortId_DL(), invoke};
}

// A main-thread engine may leave its isolate between tasks. While the OS
// tracks a control, the next engine task may not run until tracking ends.
// Re-enter only when the VM confirms ownership. Never wait for another thread.
static bool nuiInvoke(NUIDispatch action) {
  if (!action.invoke || !action.isolate || !NSThread.isMainThread) return false;
  Dart_Isolate current = Dart_CurrentIsolate_DL();
  if (current == action.isolate) {
    action.invoke();
    return true;
  }
  if (current || !Dart_GetCurrentThreadOwnsIsolate_DL(action.port)) return false;
  Dart_EnterIsolate_DL(action.isolate);
  @try {
    action.invoke();
  } @finally {
    Dart_ExitIsolate_DL();
  }
  return true;
}

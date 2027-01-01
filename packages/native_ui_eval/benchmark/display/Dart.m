#import "Driver.h"
#import "nui_dispatch.h"

static NUIOwner owner;
static DisplayStep callback;

static void change(int phase, int index) {
  nuiInvoke(owner, ^{ callback(phase, index); });
}

bool startDisplay(void *api, NSView *container, DisplayStep step) {
  owner = nuiOwner(api);
  if (!owner.isolate) return false;
  callback = step;
  runDisplay(container, change);
  return true;
}

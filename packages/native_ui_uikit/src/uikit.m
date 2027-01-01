#import <UIKit/UIKit.h>

#import "nui_dispatch.h"
#import "controls.h"

bool nui_uikit_main_thread(void) { return NSThread.isMainThread; }

@interface NUIMobileContainer : UIView
@end
@implementation NUIMobileContainer
@end

void *nui_uikit_container(void) { return (__bridge_retained void *)[NUIMobileContainer new]; }

void *nui_uikit_glass(double cornerRadius) {
  UIVisualEffect *effect;
  if (@available(iOS 26.0, *)) {
    effect = [UIGlassEffect effectWithStyle:UIGlassEffectStyleRegular];
  } else {
    effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial];
  }
  UIVisualEffectView *view = [[UIVisualEffectView alloc] initWithEffect:effect];
  view.layer.cornerRadius = cornerRadius;
  view.clipsToBounds = YES;
  return (__bridge_retained void *)view;
}

void *nui_uikit_label(const char *text, double size) {
  UILabel *label = [UILabel new];
  label.font = [UIFont systemFontOfSize:size];
  label.text = @(text);
  return (__bridge_retained void *)label;
}

void *nui_uikit_button(const char *title, Action action, void *api) {
  NUIMobileAction *target = [NUIMobileAction new];
  target.owner = nuiOwner(api);
  if (!target.owner.isolate) return NULL;
  target.callback = action;
  UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
  [button setTitle:@(title) forState:UIControlStateNormal];
  [button addTarget:target action:@selector(changed:) forControlEvents:UIControlEventTouchUpInside];
  objc_setAssociatedObject(button, &targetKey, target, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
  return (__bridge_retained void *)button;
}

void nui_uikit_add(UIView *parent, UIView *child) {
  if ([parent isKindOfClass:UIVisualEffectView.class]) parent = ((UIVisualEffectView *)parent).contentView;
  [parent addSubview:child];
}

void nui_uikit_move_before(UIView *child, UIView *reference) {
  if (reference) [child.superview insertSubview:child belowSubview:reference];
  else [child.superview bringSubviewToFront:child];
}

void nui_uikit_text(UIView *view, const char *text) {
  if ([view isKindOfClass:UIButton.class])
    [(UIButton *)view setTitle:@(text) forState:UIControlStateNormal];
  else
    ((UILabel *)view).text = @(text);
}

void nui_uikit_frame(UIView *view, double x, double y, double width, double height) {
  if ([view isKindOfClass:NUIMobileContainer.class]) view.hidden = width == 0 || height == 0;
  view.frame = CGRectMake(x, y, width, height);
}

void nui_uikit_measure(UIView *view, double *out) {
  CGSize size = nuiSize(view);
  out[0] = MAX(0, ceil(size.width));
  out[1] = MAX(0, ceil(size.height));
}

void nui_uikit_press(UIButton *button) {
  [button sendActionsForControlEvents:UIControlEventTouchUpInside];
}

void nui_uikit_release(void *handle) {
  UIView *view = (__bridge_transfer UIView *)handle;
  nuiDisconnect(view);
  [view removeFromSuperview];
}

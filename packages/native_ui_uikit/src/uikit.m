#import <UIKit/UIKit.h>

typedef void (*Action)(void);
#import "controls.h"

@interface NUIMobileButton : UIButton
@property(nonatomic) Action callback;
@end
@implementation NUIMobileButton
- (void)pressed:(id)sender {
  if (_callback) _callback();
}
@end

bool nui_uikit_main_thread(void) { return NSThread.isMainThread; }

void *nui_uikit_container(void) { return (__bridge_retained void *)[UIView new]; }

void *nui_uikit_label(const char *text, double size) {
  UILabel *label = [UILabel new];
  label.font = [UIFont systemFontOfSize:size];
  label.text = @(text);
  return (__bridge_retained void *)label;
}

void *nui_uikit_button(const char *title, Action action) {
  NUIMobileButton *button = [NUIMobileButton new];
  [button setTitle:@(title) forState:UIControlStateNormal];
  [button setTitleColor:button.tintColor forState:UIControlStateNormal];
  [button setTitleColor:[button.tintColor colorWithAlphaComponent:0.5] forState:UIControlStateHighlighted];
  button.callback = action;
  [button addTarget:button action:@selector(pressed:) forControlEvents:UIControlEventTouchUpInside];
  return (__bridge_retained void *)button;
}

void nui_uikit_add(UIView *parent, UIView *child) { [parent addSubview:child]; }

void nui_uikit_text(UIView *view, const char *text) {
  if ([view isKindOfClass:UIButton.class])
    [(UIButton *)view setTitle:@(text) forState:UIControlStateNormal];
  else
    ((UILabel *)view).text = @(text);
}

void nui_uikit_frame(UIView *view, double x, double y, double width, double height) {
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
  if ([view isKindOfClass:NUIMobileButton.class]) ((NUIMobileButton *)view).callback = NULL;
  nuiDisconnect(view);
  [view removeFromSuperview];
}

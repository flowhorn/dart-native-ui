#import <Metal/Metal.h>
#include <stdint.h>
#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <UIKit/UIKit.h>

#if !__has_feature(objc_arc)
#error "This file must be compiled with ARC enabled"
#endif

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"

typedef struct {
  int64_t version;
  void* (*newWaiter)(void);
  void (*awaitWaiter)(void*);
  void* (*currentIsolate)(void);
  void (*enterIsolate)(void*);
  void (*exitIsolate)(void);
  int64_t (*getMainPortId)(void);
  bool (*getCurrentThreadOwnsIsolate)(int64_t);
  void (*invokeListenerPortBlock)(int64_t port, void*);
  void (*invokeBlockingPortBlock)(int64_t port, void*, void*);
} DOBJC_Context;

id objc_retainBlock(id);

#define BLOCKING_BLOCK_IMPL(ctx, TYPE, SIG, INVOKE_DIRECT, INVOKE_LISTENER)    \
  assert(ctx->version >= 1);                                                   \
  void* targetIsolate = ctx->currentIsolate();                                 \
  int64_t targetPort = ctx->getMainPortId == NULL ? 0 : ctx->getMainPortId();  \
  __block __weak TYPE weakSelfBlock = nil;                                     \
  TYPE strongSelfBlock = [SIG {                                                \
    void* currentIsolate = ctx->currentIsolate();                              \
    bool mayEnterIsolate =                                                     \
        currentIsolate == NULL &&                                              \
        ctx->getCurrentThreadOwnsIsolate != NULL &&                            \
        ctx->getCurrentThreadOwnsIsolate(targetPort);                          \
    if (currentIsolate == targetIsolate || mayEnterIsolate) {                  \
      if (mayEnterIsolate) {                                                   \
        ctx->enterIsolate(targetIsolate);                                      \
      }                                                                        \
      INVOKE_DIRECT;                                                           \
      if (mayEnterIsolate) {                                                   \
        ctx->exitIsolate();                                                    \
      }                                                                        \
    } else {                                                                   \
      void* waiter = ctx->newWaiter();                                         \
      TYPE selfRetain = [weakSelfBlock copy];                                  \
      INVOKE_LISTENER;                                                         \
      ctx->awaitWaiter(waiter);                                                \
      (void)selfRetain;                                                        \
    }                                                                          \
  } copy];                                                                     \
  weakSelfBlock = strongSelfBlock;                                             \
  return strongSelfBlock;


__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_CAAction(void) { return @protocol(CAAction); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_CAAnimationDelegate(void) { return @protocol(CAAnimationDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_CALayerDelegate(void) { return @protocol(CALayerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_CALayoutManager(void) { return @protocol(CALayoutManager); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_CAMediaTiming(void) { return @protocol(CAMediaTiming); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_CLBodyIdentifiable(void) { return @protocol(CLBodyIdentifiable); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_CMBodyIdentifiable(void) { return @protocol(CMBodyIdentifiable); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_CTAdaptiveImageProviding(void) { return @protocol(CTAdaptiveImageProviding); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_MTLTexture(void) { return @protocol(MTLTexture); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSCollectionLayoutContainer(void) { return @protocol(NSCollectionLayoutContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSCollectionLayoutEnvironment(void) { return @protocol(NSCollectionLayoutEnvironment); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSCollectionLayoutVisibleItem(void) { return @protocol(NSCollectionLayoutVisibleItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSExtensionRequestHandling(void) { return @protocol(NSExtensionRequestHandling); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSFilePresenter(void) { return @protocol(NSFilePresenter); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSLayoutManagerDelegate(void) { return @protocol(NSLayoutManagerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSPredicateValidating(void) { return @protocol(NSPredicateValidating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSProgressReporting(void) { return @protocol(NSProgressReporting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextAttachmentContainer(void) { return @protocol(NSTextAttachmentContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextAttachmentLayout(void) { return @protocol(NSTextAttachmentLayout); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextContentManagerDelegate(void) { return @protocol(NSTextContentManagerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextContentStorageDelegate(void) { return @protocol(NSTextContentStorageDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextElementProvider(void) { return @protocol(NSTextElementProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextLayoutManagerDelegate(void) { return @protocol(NSTextLayoutManagerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextLayoutOrientationProvider(void) { return @protocol(NSTextLayoutOrientationProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextLocation(void) { return @protocol(NSTextLocation); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextSelectionDataSource(void) { return @protocol(NSTextSelectionDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextStorageDelegate(void) { return @protocol(NSTextStorageDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextStorageObserving(void) { return @protocol(NSTextStorageObserving); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextViewportLayoutControllerDelegate(void) { return @protocol(NSTextViewportLayoutControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextViewportRenderingSurface(void) { return @protocol(NSTextViewportRenderingSurface); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSTextViewportRenderingSurfaceKey(void) { return @protocol(NSTextViewportRenderingSurfaceKey); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_NSUserActivityDelegate(void) { return @protocol(NSUserActivityDelegate); }

typedef struct CATransform3D  (^_ProtocolTrampoline)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct CATransform3D  _1bc7x65_protocolTrampoline_11izgv5(id target, void * sel) {
  return ((_ProtocolTrampoline)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct CGAffineTransform  (^_ProtocolTrampoline_1)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct CGAffineTransform  _1bc7x65_protocolTrampoline_8o6he9(id target, void * sel) {
  return ((_ProtocolTrampoline_1)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct CGAffineTransform  (^_ProtocolTrampoline_2)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGAffineTransform  _1bc7x65_protocolTrampoline_1mbheo7(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_2)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef double  (^_ProtocolTrampoline_3)(void * sel, id arg1, unsigned long arg2, struct CGRect arg3);
__attribute__((visibility("default"))) __attribute__((used))
double  _1bc7x65_protocolTrampoline_1csvj5s(id target, void * sel, id arg1, unsigned long arg2, struct CGRect arg3) {
  return ((_ProtocolTrampoline_3)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef double  (^_ProtocolTrampoline_4)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
double  _1bc7x65_protocolTrampoline_1x666sm(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_4)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef double  (^_ProtocolTrampoline_5)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
double  _1bc7x65_protocolTrampoline_mj5w82(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_5)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef double  (^_ProtocolTrampoline_6)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
double  _1bc7x65_protocolTrampoline_5bm8w8(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_6)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef double  (^_ProtocolTrampoline_7)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
double  _1bc7x65_protocolTrampoline_1kspct0(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_7)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGImage *  (^_ProtocolTrampoline_8)(void * sel, struct CGSize arg1, double arg2, struct CGPoint * arg3, struct CGSize * arg4);
__attribute__((visibility("default"))) __attribute__((used))
struct CGImage *  _1bc7x65_protocolTrampoline_1p89e63(id target, void * sel, struct CGSize arg1, double arg2, struct CGPoint * arg3, struct CGSize * arg4) {
  return ((_ProtocolTrampoline_8)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef struct CGPoint  (^_ProtocolTrampoline_9)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct CGPoint  _1bc7x65_protocolTrampoline_7ohnx8(id target, void * sel) {
  return ((_ProtocolTrampoline_9)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct CGPoint  (^_ProtocolTrampoline_10)(void * sel, struct CGPoint arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGPoint  _1bc7x65_protocolTrampoline_17ipln5(id target, void * sel, struct CGPoint arg1, id arg2) {
  return ((_ProtocolTrampoline_10)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGPoint  (^_ProtocolTrampoline_11)(void * sel, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGPoint  _1bc7x65_protocolTrampoline_pftu99(id target, void * sel, id arg1, struct CGPoint arg2) {
  return ((_ProtocolTrampoline_11)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGPoint  (^_ProtocolTrampoline_12)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGPoint  _1bc7x65_protocolTrampoline_1hsw88y(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_12)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGRect  (^_ProtocolTrampoline_13)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_1c3uc0w(id target, void * sel) {
  return ((_ProtocolTrampoline_13)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct CGRect  (^_ProtocolTrampoline_14)(void * sel, struct CGRect arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_1k2xa69(id target, void * sel, struct CGRect arg1) {
  return ((_ProtocolTrampoline_14)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGRect  (^_ProtocolTrampoline_15)(void * sel, struct CGRect arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_1sh7l9z(id target, void * sel, struct CGRect arg1, id arg2) {
  return ((_ProtocolTrampoline_15)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGRect  (^_ProtocolTrampoline_16)(void * sel, id arg1, id arg2, id arg3, struct CGRect arg4, struct CGPoint arg5);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_1ravc6k(id target, void * sel, id arg1, id arg2, id arg3, struct CGRect arg4, struct CGPoint arg5) {
  return ((_ProtocolTrampoline_16)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef struct CGRect  (^_ProtocolTrampoline_17)(void * sel, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_1xyboba(id target, void * sel, long arg1) {
  return ((_ProtocolTrampoline_17)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGRect  (^_ProtocolTrampoline_18)(void * sel, id arg1, unsigned long arg2, id arg3, struct CGRect arg4, struct CGPoint arg5, unsigned long arg6);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_dunsuy(id target, void * sel, id arg1, unsigned long arg2, id arg3, struct CGRect arg4, struct CGPoint arg5, unsigned long arg6) {
  return ((_ProtocolTrampoline_18)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

typedef struct CGRect  (^_ProtocolTrampoline_19)(void * sel, id arg1, struct CGRect arg2, struct CGPoint arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_iqdvkd(id target, void * sel, id arg1, struct CGRect arg2, struct CGPoint arg3, unsigned long arg4) {
  return ((_ProtocolTrampoline_19)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef struct CGRect  (^_ProtocolTrampoline_20)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_szn7s6(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_20)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGRect  (^_ProtocolTrampoline_21)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1bc7x65_protocolTrampoline_bl8dec(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_21)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGSize  (^_ProtocolTrampoline_22)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1bc7x65_protocolTrampoline_1j20mp(id target, void * sel) {
  return ((_ProtocolTrampoline_22)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct CGSize  (^_ProtocolTrampoline_23)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1bc7x65_protocolTrampoline_xmxmuf(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_23)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGSize  (^_ProtocolTrampoline_24)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1bc7x65_protocolTrampoline_ckubc3(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_24)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef struct CGSize  (^_ProtocolTrampoline_25)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1bc7x65_protocolTrampoline_141imqv(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_25)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef struct CGSize  (^_ProtocolTrampoline_26)(void * sel, id arg1, struct CGSize arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1bc7x65_protocolTrampoline_gnbb7x(id target, void * sel, id arg1, struct CGSize arg2) {
  return ((_ProtocolTrampoline_26)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_27)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_xr62hr(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_27)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_28)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1mbt9g9(id target, void * sel) {
  return ((_ProtocolTrampoline_28)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_29)(void * sel, struct CGRect arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_12thpau(id target, void * sel, struct CGRect arg1) {
  return ((_ProtocolTrampoline_29)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_30)(void * sel, unsigned long arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_3nbx5e(id target, void * sel, unsigned long arg1) {
  return ((_ProtocolTrampoline_30)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_31)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1yw2rcr(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_31)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_32)(void * sel, id arg1, id arg2, id arg3, struct CGPoint arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_8oua50(id target, void * sel, id arg1, id arg2, id arg3, struct CGPoint arg4) {
  return ((_ProtocolTrampoline_32)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_33)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_zi5eed(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_33)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_34)(void * sel, id arg1, id arg2, struct CGPoint arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_11umze2(id target, void * sel, id arg1, id arg2, struct CGPoint arg3) {
  return ((_ProtocolTrampoline_34)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_35)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1xvw1tx(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_35)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_36)(void * sel, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_qfyidt(id target, void * sel, id arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_36)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_37)(void * sel, id arg1, struct _NSRange arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_ggvik5(id target, void * sel, id arg1, struct _NSRange arg2) {
  return ((_ProtocolTrampoline_37)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_38)(void * sel, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_ldbu1n(id target, void * sel, long arg1) {
  return ((_ProtocolTrampoline_38)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_39)(void * sel, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_17vitjj(id target, void * sel, id arg1, long arg2, long arg3) {
  return ((_ProtocolTrampoline_39)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef NSComparisonResult  (^_ProtocolTrampoline_40)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
NSComparisonResult  _1bc7x65_protocolTrampoline_1dp38tu(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_40)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef NSComparisonResult  (^_ProtocolTrampoline_41)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
NSComparisonResult  _1bc7x65_protocolTrampoline_1939q40(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_41)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef NSComparisonResult  (^_ProtocolTrampoline_42)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSComparisonResult  _1bc7x65_protocolTrampoline_1xws32k(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_42)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef NSControlCharacterAction  (^_ProtocolTrampoline_43)(void * sel, id arg1, NSControlCharacterAction arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
NSControlCharacterAction  _1bc7x65_protocolTrampoline_505ew6(id target, void * sel, id arg1, NSControlCharacterAction arg2, unsigned long arg3) {
  return ((_ProtocolTrampoline_43)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_44)(void * sel, id arg1, UITextStorageDirection arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1raep0i(id target, void * sel, id arg1, UITextStorageDirection arg2) {
  return ((_ProtocolTrampoline_44)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct NSDirectionalEdgeInsets  (^_ProtocolTrampoline_45)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct NSDirectionalEdgeInsets  _1bc7x65_protocolTrampoline_1qyypoa(id target, void * sel) {
  return ((_ProtocolTrampoline_45)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSDirectionalRectEdge  (^_ProtocolTrampoline_46)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSDirectionalRectEdge  _1bc7x65_protocolTrampoline_1dpzpu7(id target, void * sel) {
  return ((_ProtocolTrampoline_46)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_47)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1tgdqpb(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_47)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef long  (^_ProtocolTrampoline_48)(void * sel, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
long  _1bc7x65_protocolTrampoline_1aeg7rq(id target, void * sel, struct CGPoint arg1) {
  return ((_ProtocolTrampoline_48)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef long  (^_ProtocolTrampoline_49)(void * sel, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
long  _1bc7x65_protocolTrampoline_1p78ubn(id target, void * sel, long arg1) {
  return ((_ProtocolTrampoline_49)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef long  (^_ProtocolTrampoline_50)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
long  _1bc7x65_protocolTrampoline_sqbvvb(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_50)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef long  (^_ProtocolTrampoline_51)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
long  _1bc7x65_protocolTrampoline_1e5b3dp(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_51)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef long  (^_ProtocolTrampoline_52)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
long  _1bc7x65_protocolTrampoline_evw03x(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_52)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef long  (^_ProtocolTrampoline_53)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
long  _1bc7x65_protocolTrampoline_12jo9nb(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_53)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_54)(void * sel, long arg1, id arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1x2cudb(id target, void * sel, long arg1, id arg2, struct CGSize arg3) {
  return ((_ProtocolTrampoline_54)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_55)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1q0i84(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_55)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct _NSRange  (^_ProtocolTrampoline_56)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct _NSRange  _1bc7x65_protocolTrampoline_1mh5vs9(id target, void * sel) {
  return ((_ProtocolTrampoline_56)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_57)(void * sel, id arg1, id arg2, struct _NSRange * arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_166s821(id target, void * sel, id arg1, id arg2, struct _NSRange * arg3) {
  return ((_ProtocolTrampoline_57)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef NSTextLayoutOrientation  (^_ProtocolTrampoline_58)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSTextLayoutOrientation  _1bc7x65_protocolTrampoline_1hcgfk1(id target, void * sel) {
  return ((_ProtocolTrampoline_58)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_59)(void * sel, struct CGPoint arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1cizpv0(id target, void * sel, struct CGPoint arg1, id arg2) {
  return ((_ProtocolTrampoline_59)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_60)(void * sel, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1u4xn97(id target, void * sel, id arg1, BOOL arg2) {
  return ((_ProtocolTrampoline_60)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_61)(void * sel, NSTextSelectionGranularity arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1msw0hl(id target, void * sel, NSTextSelectionGranularity arg1, id arg2) {
  return ((_ProtocolTrampoline_61)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef NSTextSelectionNavigationLayoutOrientation  (^_ProtocolTrampoline_62)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSTextSelectionNavigationLayoutOrientation  _1bc7x65_protocolTrampoline_1kcz7dl(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_62)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef NSTextSelectionNavigationWritingDirection  (^_ProtocolTrampoline_63)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSTextSelectionNavigationWritingDirection  _1bc7x65_protocolTrampoline_1kewuno(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_63)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef unsigned long  (^_ProtocolTrampoline_64)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
unsigned long  _1bc7x65_protocolTrampoline_1ckyi24(id target, void * sel) {
  return ((_ProtocolTrampoline_64)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef unsigned long  (^_ProtocolTrampoline_65)(void * sel, id arg1, unsigned short * arg2, NSGlyphProperty * arg3, unsigned long * arg4, id arg5, struct _NSRange arg6);
__attribute__((visibility("default"))) __attribute__((used))
unsigned long  _1bc7x65_protocolTrampoline_1njk2hu(id target, void * sel, id arg1, unsigned short * arg2, NSGlyphProperty * arg3, unsigned long * arg4, id arg5, struct _NSRange arg6) {
  return ((_ProtocolTrampoline_65)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

typedef NSWritingDirection  (^_ProtocolTrampoline_66)(void * sel, id arg1, UITextStorageDirection arg2);
__attribute__((visibility("default"))) __attribute__((used))
NSWritingDirection  _1bc7x65_protocolTrampoline_3fkmba(id target, void * sel, id arg1, UITextStorageDirection arg2) {
  return ((_ProtocolTrampoline_66)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UIAccessibilityContrast  (^_ProtocolTrampoline_67)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIAccessibilityContrast  _1bc7x65_protocolTrampoline_1y291i1(id target, void * sel) {
  return ((_ProtocolTrampoline_67)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIBarPosition  (^_ProtocolTrampoline_68)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIBarPosition  _1bc7x65_protocolTrampoline_qartj1(id target, void * sel) {
  return ((_ProtocolTrampoline_68)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIBarPosition  (^_ProtocolTrampoline_69)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
UIBarPosition  _1bc7x65_protocolTrampoline_1aqbt4z(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_69)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef UICollectionElementCategory  (^_ProtocolTrampoline_70)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UICollectionElementCategory  _1bc7x65_protocolTrampoline_tzdamv(id target, void * sel) {
  return ((_ProtocolTrampoline_70)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_71)(void * sel, struct objc_selector * arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1mllhpc(id target, void * sel, struct objc_selector * arg1, id arg2) {
  return ((_ProtocolTrampoline_71)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_72)(void * sel, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_uah4a0(id target, void * sel, id arg1, struct CGPoint arg2) {
  return ((_ProtocolTrampoline_72)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UIContextMenuInteractionCommitStyle  (^_ProtocolTrampoline_73)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIContextMenuInteractionCommitStyle  _1bc7x65_protocolTrampoline_14zx8fx(id target, void * sel) {
  return ((_ProtocolTrampoline_73)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIDisplayGamut  (^_ProtocolTrampoline_74)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIDisplayGamut  _1bc7x65_protocolTrampoline_rbevjh(id target, void * sel) {
  return ((_ProtocolTrampoline_74)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIDropOperation  (^_ProtocolTrampoline_75)(void * sel, id arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
UIDropOperation  _1bc7x65_protocolTrampoline_3ho217(id target, void * sel, id arg1, id arg2, id arg3, id arg4, id arg5) {
  return ((_ProtocolTrampoline_75)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef UIDropOperation  (^_ProtocolTrampoline_76)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
UIDropOperation  _1bc7x65_protocolTrampoline_u40h2n(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_76)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef UIDropSessionProgressIndicatorStyle  (^_ProtocolTrampoline_77)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIDropSessionProgressIndicatorStyle  _1bc7x65_protocolTrampoline_1etxt4l(id target, void * sel) {
  return ((_ProtocolTrampoline_77)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIDynamicItemCollisionBoundsType  (^_ProtocolTrampoline_78)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIDynamicItemCollisionBoundsType  _1bc7x65_protocolTrampoline_ku69ws(id target, void * sel) {
  return ((_ProtocolTrampoline_78)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct UIEdgeInsets  (^_ProtocolTrampoline_79)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct UIEdgeInsets  _1bc7x65_protocolTrampoline_1rtilx3(id target, void * sel) {
  return ((_ProtocolTrampoline_79)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct UIEdgeInsets  (^_ProtocolTrampoline_80)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct UIEdgeInsets  _1bc7x65_protocolTrampoline_spyj1t(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_80)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef UIFocusItemDeferralMode  (^_ProtocolTrampoline_81)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIFocusItemDeferralMode  _1bc7x65_protocolTrampoline_1qeotwu(id target, void * sel) {
  return ((_ProtocolTrampoline_81)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIForceTouchCapability  (^_ProtocolTrampoline_82)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIForceTouchCapability  _1bc7x65_protocolTrampoline_1v6iqyx(id target, void * sel) {
  return ((_ProtocolTrampoline_82)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIImageDynamicRange  (^_ProtocolTrampoline_83)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIImageDynamicRange  _1bc7x65_protocolTrampoline_s20jvy(id target, void * sel) {
  return ((_ProtocolTrampoline_83)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_84)(void * sel, struct CGRect arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1a7e3u0(id target, void * sel, struct CGRect arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_84)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_85)(void * sel, struct CGRect arg1, id arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_qwb72h(id target, void * sel, struct CGRect arg1, id arg2, unsigned long arg3) {
  return ((_ProtocolTrampoline_85)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_86)(void * sel, id arg1, id arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_18mw7aj(id target, void * sel, id arg1, id arg2, struct CGSize arg3) {
  return ((_ProtocolTrampoline_86)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef UIInterfaceOrientationMask  (^_ProtocolTrampoline_87)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
UIInterfaceOrientationMask  _1bc7x65_protocolTrampoline_197itbk(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_87)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UIInterfaceOrientationMask  (^_ProtocolTrampoline_88)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
UIInterfaceOrientationMask  _1bc7x65_protocolTrampoline_l5rsi(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_88)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef UIInterfaceOrientation  (^_ProtocolTrampoline_89)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
UIInterfaceOrientation  _1bc7x65_protocolTrampoline_1ahzoma(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_89)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef UIKeyboardAppearance  (^_ProtocolTrampoline_90)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIKeyboardAppearance  _1bc7x65_protocolTrampoline_ht8968(id target, void * sel) {
  return ((_ProtocolTrampoline_90)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIKeyboardType  (^_ProtocolTrampoline_91)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIKeyboardType  _1bc7x65_protocolTrampoline_na2jiy(id target, void * sel) {
  return ((_ProtocolTrampoline_91)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UILegibilityWeight  (^_ProtocolTrampoline_92)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UILegibilityWeight  _1bc7x65_protocolTrampoline_nppfkr(id target, void * sel) {
  return ((_ProtocolTrampoline_92)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UILetterformAwareSizingRule  (^_ProtocolTrampoline_93)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UILetterformAwareSizingRule  _1bc7x65_protocolTrampoline_o2xzcr(id target, void * sel) {
  return ((_ProtocolTrampoline_93)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIListEnvironment  (^_ProtocolTrampoline_94)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIListEnvironment  _1bc7x65_protocolTrampoline_ytxobw(id target, void * sel) {
  return ((_ProtocolTrampoline_94)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIMenuElementAttributes  (^_ProtocolTrampoline_95)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIMenuElementAttributes  _1bc7x65_protocolTrampoline_1tmn9mr(id target, void * sel) {
  return ((_ProtocolTrampoline_95)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIMenuElementImageVisibility  (^_ProtocolTrampoline_96)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIMenuElementImageVisibility  _1bc7x65_protocolTrampoline_1urtz0f(id target, void * sel) {
  return ((_ProtocolTrampoline_96)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIMenuElementRepeatBehavior  (^_ProtocolTrampoline_97)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIMenuElementRepeatBehavior  _1bc7x65_protocolTrampoline_1ctlj1n(id target, void * sel) {
  return ((_ProtocolTrampoline_97)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIMenuElementState  (^_ProtocolTrampoline_98)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIMenuElementState  _1bc7x65_protocolTrampoline_gvl1rz(id target, void * sel) {
  return ((_ProtocolTrampoline_98)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_99)(void * sel, id arg1, struct _NSRange arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_166zki3(id target, void * sel, id arg1, struct _NSRange arg2, id arg3) {
  return ((_ProtocolTrampoline_99)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef UIModalPresentationStyle  (^_ProtocolTrampoline_100)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIModalPresentationStyle  _1bc7x65_protocolTrampoline_1p9y19b(id target, void * sel) {
  return ((_ProtocolTrampoline_100)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIModalPresentationStyle  (^_ProtocolTrampoline_101)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
UIModalPresentationStyle  _1bc7x65_protocolTrampoline_dqanvp(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_101)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef UIModalPresentationStyle  (^_ProtocolTrampoline_102)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
UIModalPresentationStyle  _1bc7x65_protocolTrampoline_1b495tn(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_102)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UINSToolbarItemPresentationSize  (^_ProtocolTrampoline_103)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UINSToolbarItemPresentationSize  _1bc7x65_protocolTrampoline_ky0mvb(id target, void * sel) {
  return ((_ProtocolTrampoline_103)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UINavigationBarNSToolbarSection  (^_ProtocolTrampoline_104)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
UINavigationBarNSToolbarSection  _1bc7x65_protocolTrampoline_1d0ihm3(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_104)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef UIPageViewControllerSpineLocation  (^_ProtocolTrampoline_105)(void * sel, id arg1, UIInterfaceOrientation arg2);
__attribute__((visibility("default"))) __attribute__((used))
UIPageViewControllerSpineLocation  _1bc7x65_protocolTrampoline_wstwps(id target, void * sel, id arg1, UIInterfaceOrientation arg2) {
  return ((_ProtocolTrampoline_105)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UIPrinterCutterBehavior  (^_ProtocolTrampoline_106)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
UIPrinterCutterBehavior  _1bc7x65_protocolTrampoline_123jp2s(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_106)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UIReturnKeyType  (^_ProtocolTrampoline_107)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIReturnKeyType  _1bc7x65_protocolTrampoline_lj3zeo(id target, void * sel) {
  return ((_ProtocolTrampoline_107)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UISceneCaptureState  (^_ProtocolTrampoline_108)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UISceneCaptureState  _1bc7x65_protocolTrampoline_dxga5i(id target, void * sel) {
  return ((_ProtocolTrampoline_108)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UISplitViewControllerColumn  (^_ProtocolTrampoline_109)(void * sel, id arg1, UISplitViewControllerColumn arg2);
__attribute__((visibility("default"))) __attribute__((used))
UISplitViewControllerColumn  _1bc7x65_protocolTrampoline_15hh5db(id target, void * sel, id arg1, UISplitViewControllerColumn arg2) {
  return ((_ProtocolTrampoline_109)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UISplitViewControllerDisplayMode  (^_ProtocolTrampoline_110)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
UISplitViewControllerDisplayMode  _1bc7x65_protocolTrampoline_1d86oqd(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_110)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef UISplitViewControllerDisplayMode  (^_ProtocolTrampoline_111)(void * sel, id arg1, UISplitViewControllerDisplayMode arg2);
__attribute__((visibility("default"))) __attribute__((used))
UISplitViewControllerDisplayMode  _1bc7x65_protocolTrampoline_abu9b5(id target, void * sel, id arg1, UISplitViewControllerDisplayMode arg2) {
  return ((_ProtocolTrampoline_111)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UISplitViewControllerLayoutEnvironment  (^_ProtocolTrampoline_112)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UISplitViewControllerLayoutEnvironment  _1bc7x65_protocolTrampoline_rye8dh(id target, void * sel) {
  return ((_ProtocolTrampoline_112)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UISpringLoadedInteractionEffectState  (^_ProtocolTrampoline_113)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UISpringLoadedInteractionEffectState  _1bc7x65_protocolTrampoline_7dyt8b(id target, void * sel) {
  return ((_ProtocolTrampoline_113)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITabAccessoryEnvironment  (^_ProtocolTrampoline_114)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITabAccessoryEnvironment  _1bc7x65_protocolTrampoline_1vzw3vb(id target, void * sel) {
  return ((_ProtocolTrampoline_114)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITableViewCellAccessoryType  (^_ProtocolTrampoline_115)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
UITableViewCellAccessoryType  _1bc7x65_protocolTrampoline_99g1re(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_115)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UITableViewCellEditingStyle  (^_ProtocolTrampoline_116)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
UITableViewCellEditingStyle  _1bc7x65_protocolTrampoline_xo1673(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_116)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UITextAutocapitalizationType  (^_ProtocolTrampoline_117)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextAutocapitalizationType  _1bc7x65_protocolTrampoline_1xv2mzh(id target, void * sel) {
  return ((_ProtocolTrampoline_117)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextAutocorrectionType  (^_ProtocolTrampoline_118)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextAutocorrectionType  _1bc7x65_protocolTrampoline_1d3flt5(id target, void * sel) {
  return ((_ProtocolTrampoline_118)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextDragOptions  (^_ProtocolTrampoline_119)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextDragOptions  _1bc7x65_protocolTrampoline_6l01qw(id target, void * sel) {
  return ((_ProtocolTrampoline_119)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextDropEditability  (^_ProtocolTrampoline_120)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
UITextDropEditability  _1bc7x65_protocolTrampoline_1vvj0wr(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_120)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UITextGrammarCheckingType  (^_ProtocolTrampoline_121)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextGrammarCheckingType  _1bc7x65_protocolTrampoline_8m9g7j(id target, void * sel) {
  return ((_ProtocolTrampoline_121)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextInlinePredictionType  (^_ProtocolTrampoline_122)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextInlinePredictionType  _1bc7x65_protocolTrampoline_1byt4vk(id target, void * sel) {
  return ((_ProtocolTrampoline_122)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextMathExpressionCompletionType  (^_ProtocolTrampoline_123)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextMathExpressionCompletionType  _1bc7x65_protocolTrampoline_nc807a(id target, void * sel) {
  return ((_ProtocolTrampoline_123)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_124)(void * sel, struct CGSize arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1hb9fc7(id target, void * sel, struct CGSize arg1) {
  return ((_ProtocolTrampoline_124)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_125)(void * sel, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_jwxea6(id target, void * sel, struct CGPoint arg1) {
  return ((_ProtocolTrampoline_125)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_126)(void * sel, id arg1, UITextGranularity arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_17ilkfe(id target, void * sel, id arg1, UITextGranularity arg2, long arg3) {
  return ((_ProtocolTrampoline_126)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_127)(void * sel, id arg1, UITextLayoutDirection arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1n2o6o3(id target, void * sel, id arg1, UITextLayoutDirection arg2, long arg3) {
  return ((_ProtocolTrampoline_127)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_128)(void * sel, id arg1, UITextLayoutDirection arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_k9m9y9(id target, void * sel, id arg1, UITextLayoutDirection arg2) {
  return ((_ProtocolTrampoline_128)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef UITextSmartDashesType  (^_ProtocolTrampoline_129)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextSmartDashesType  _1bc7x65_protocolTrampoline_17kij6f(id target, void * sel) {
  return ((_ProtocolTrampoline_129)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextSmartInsertDeleteType  (^_ProtocolTrampoline_130)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextSmartInsertDeleteType  _1bc7x65_protocolTrampoline_1e0d9d5(id target, void * sel) {
  return ((_ProtocolTrampoline_130)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextSmartQuotesType  (^_ProtocolTrampoline_131)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextSmartQuotesType  _1bc7x65_protocolTrampoline_1v1m8o4(id target, void * sel) {
  return ((_ProtocolTrampoline_131)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextSpellCheckingType  (^_ProtocolTrampoline_132)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextSpellCheckingType  _1bc7x65_protocolTrampoline_1o7csqa(id target, void * sel) {
  return ((_ProtocolTrampoline_132)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITextStorageDirection  (^_ProtocolTrampoline_133)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITextStorageDirection  _1bc7x65_protocolTrampoline_159vyjm(id target, void * sel) {
  return ((_ProtocolTrampoline_133)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITimingCurveType  (^_ProtocolTrampoline_134)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITimingCurveType  _1bc7x65_protocolTrampoline_1b0thcs(id target, void * sel) {
  return ((_ProtocolTrampoline_134)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UITraitEnvironmentLayoutDirection  (^_ProtocolTrampoline_135)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UITraitEnvironmentLayoutDirection  _1bc7x65_protocolTrampoline_xq5tn3(id target, void * sel) {
  return ((_ProtocolTrampoline_135)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIUserInterfaceActiveAppearance  (^_ProtocolTrampoline_136)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIUserInterfaceActiveAppearance  _1bc7x65_protocolTrampoline_1r4hjnp(id target, void * sel) {
  return ((_ProtocolTrampoline_136)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIUserInterfaceIdiom  (^_ProtocolTrampoline_137)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIUserInterfaceIdiom  _1bc7x65_protocolTrampoline_105ez3b(id target, void * sel) {
  return ((_ProtocolTrampoline_137)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIUserInterfaceLevel  (^_ProtocolTrampoline_138)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIUserInterfaceLevel  _1bc7x65_protocolTrampoline_1eol91l(id target, void * sel) {
  return ((_ProtocolTrampoline_138)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIUserInterfaceSizeClass  (^_ProtocolTrampoline_139)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIUserInterfaceSizeClass  _1bc7x65_protocolTrampoline_dat8c2(id target, void * sel) {
  return ((_ProtocolTrampoline_139)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIUserInterfaceStyle  (^_ProtocolTrampoline_140)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIUserInterfaceStyle  _1bc7x65_protocolTrampoline_z9dozg(id target, void * sel) {
  return ((_ProtocolTrampoline_140)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIViewAnimatingState  (^_ProtocolTrampoline_141)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIViewAnimatingState  _1bc7x65_protocolTrampoline_19bak41(id target, void * sel) {
  return ((_ProtocolTrampoline_141)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIViewAnimationCurve  (^_ProtocolTrampoline_142)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIViewAnimationCurve  _1bc7x65_protocolTrampoline_1q1046l(id target, void * sel) {
  return ((_ProtocolTrampoline_142)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_143)(void * sel, id arg1, UIModalPresentationStyle arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_11z5u7z(id target, void * sel, id arg1, UIModalPresentationStyle arg2) {
  return ((_ProtocolTrampoline_143)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_144)(void * sel, id arg1, long arg2, long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_16qxnpx(id target, void * sel, id arg1, long arg2, long arg3, id arg4) {
  return ((_ProtocolTrampoline_144)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef UIWritingToolsBehavior  (^_ProtocolTrampoline_145)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIWritingToolsBehavior  _1bc7x65_protocolTrampoline_10qz50q(id target, void * sel) {
  return ((_ProtocolTrampoline_145)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef UIWritingToolsResultOptions  (^_ProtocolTrampoline_146)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
UIWritingToolsResultOptions  _1bc7x65_protocolTrampoline_ezd7fj(id target, void * sel) {
  return ((_ProtocolTrampoline_146)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef BOOL  (^_ProtocolTrampoline_147)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_e3qsqz(id target, void * sel) {
  return ((_ProtocolTrampoline_147)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef BOOL  (^_ProtocolTrampoline_148)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_3su7tt(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_148)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef BOOL  (^_ProtocolTrampoline_149)(void * sel, id arg1, id * arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_joosg4(id target, void * sel, id arg1, id * arg2) {
  return ((_ProtocolTrampoline_149)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_150)(void * sel, id arg1, id arg2, id arg3, id * arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_kag8fk(id target, void * sel, id arg1, id arg2, id arg3, id * arg4) {
  return ((_ProtocolTrampoline_150)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_151)(void * sel, id arg1, struct CGRect * arg2, struct CGRect * arg3, double * arg4, id arg5, struct _NSRange arg6);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_1p38w4s(id target, void * sel, id arg1, struct CGRect * arg2, struct CGRect * arg3, double * arg4, id arg5, struct _NSRange arg6) {
  return ((_ProtocolTrampoline_151)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

typedef BOOL  (^_ProtocolTrampoline_152)(void * sel, id arg1, unsigned long arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_16fgsa(id target, void * sel, id arg1, unsigned long arg2) {
  return ((_ProtocolTrampoline_152)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_153)(void * sel, NSPredicateOperatorType arg1, id * arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_f46pvg(id target, void * sel, NSPredicateOperatorType arg1, id * arg2) {
  return ((_ProtocolTrampoline_153)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_154)(void * sel, id arg1, id arg2, NSTextContentManagerEnumerationOptions arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_r3hakm(id target, void * sel, id arg1, id arg2, NSTextContentManagerEnumerationOptions arg3) {
  return ((_ProtocolTrampoline_154)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_155)(void * sel, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_t3vpwz(id target, void * sel, id arg1, id arg2, BOOL arg3) {
  return ((_ProtocolTrampoline_155)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_156)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_2n06mv(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_156)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_157)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_jk8du5(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_157)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_158)(void * sel, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_1em3l8z(id target, void * sel, id arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_158)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_159)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_rptcvw(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_159)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_160)(void * sel, id arg1, struct objc_selector * arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_1yp3wri(id target, void * sel, id arg1, struct objc_selector * arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_160)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_161)(void * sel, id arg1, struct objc_selector * arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_122cere(id target, void * sel, id arg1, struct objc_selector * arg2) {
  return ((_ProtocolTrampoline_161)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_162)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_1ae3jer(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_162)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_163)(void * sel, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_g0ff12(id target, void * sel, id arg1, struct CGPoint arg2) {
  return ((_ProtocolTrampoline_163)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_164)(void * sel, id arg1, struct _NSRange arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_u18wpp(id target, void * sel, id arg1, struct _NSRange arg2, id arg3) {
  return ((_ProtocolTrampoline_164)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_165)(void * sel, id arg1, id arg2, UIInterfaceOrientation arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_crkhyo(id target, void * sel, id arg1, id arg2, UIInterfaceOrientation arg3) {
  return ((_ProtocolTrampoline_165)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_166)(void * sel, id arg1, UITextGranularity arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_szbl4c(id target, void * sel, id arg1, UITextGranularity arg2, long arg3) {
  return ((_ProtocolTrampoline_166)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_167)(void * sel, id arg1, id arg2, struct _NSRange arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_132e89p(id target, void * sel, id arg1, id arg2, struct _NSRange arg3) {
  return ((_ProtocolTrampoline_167)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_168)(void * sel, id arg1, id arg2, struct _NSRange arg3, UITextItemInteraction arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_11bdmat(id target, void * sel, id arg1, id arg2, struct _NSRange arg3, UITextItemInteraction arg4) {
  return ((_ProtocolTrampoline_168)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_169)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_1ja9agx(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_169)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_170)(void * sel, id arg1, id arg2, UIWebViewNavigationType arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_162dnig(id target, void * sel, id arg1, id arg2, UIWebViewNavigationType arg3) {
  return ((_ProtocolTrampoline_170)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_171)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_23kxg8(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_171)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef BOOL  (^_ProtocolTrampoline_172)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1bc7x65_protocolTrampoline_jogy9n(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_172)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef double  (^_ProtocolTrampoline_173)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
double  _1bc7x65_protocolTrampoline_tfvuzk(id target, void * sel) {
  return ((_ProtocolTrampoline_173)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef float  (^_ProtocolTrampoline_174)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
float  _1bc7x65_protocolTrampoline_66c10j(id target, void * sel) {
  return ((_ProtocolTrampoline_174)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef float  (^_ProtocolTrampoline_175)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
float  _1bc7x65_protocolTrampoline_1o407rf(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_175)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef long  (^_ProtocolTrampoline_176)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
long  _1bc7x65_protocolTrampoline_fai2e9(id target, void * sel) {
  return ((_ProtocolTrampoline_176)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1pl9qdv : NSObject
@property (copy) id block;

@end
@implementation _1bc7x65_BlockArgs_1pl9qdv
@end

typedef void  (^_ListenerTrampoline)(void);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline _1bc7x65_wrapListenerBlock_1pl9qdv(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline weakSelfBlock = nil;
  _ListenerTrampoline strongSelfBlock = [^void() {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1pl9qdv* args = [[_1bc7x65_BlockArgs_1pl9qdv alloc] init];
      args.block = weakSelfBlock;

      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline)(void * waiter);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline _1bc7x65_wrapBlockingBlock_1pl9qdv(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline, ^void(), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1pl9qdv* args = [[_1bc7x65_BlockArgs_1pl9qdv alloc] init];
      args.block = weakSelfBlock;

      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1pl9qdv* args = [[_1bc7x65_BlockArgs_1pl9qdv alloc] init];
      args.block = weakSelfBlock;

      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_xtuoz7 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@end
@implementation _1bc7x65_BlockArgs_xtuoz7
@end

typedef void  (^_ListenerTrampoline_1)(id arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_1 _1bc7x65_wrapListenerBlock_xtuoz7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_1 weakSelfBlock = nil;
  _ListenerTrampoline_1 strongSelfBlock = [^void(id arg0) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xtuoz7* args = [[_1bc7x65_BlockArgs_xtuoz7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_1)(void * waiter, id arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_1 _1bc7x65_wrapBlockingBlock_xtuoz7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_1, ^void(id arg0), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xtuoz7* args = [[_1bc7x65_BlockArgs_xtuoz7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xtuoz7* args = [[_1bc7x65_BlockArgs_xtuoz7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_o4flre : NSObject
@property (copy) id block;
@property double arg0;
@property (strong) id arg1;
@property BOOL arg2;
@property BOOL * arg3;
@end
@implementation _1bc7x65_BlockArgs_o4flre
@end

typedef void  (^_ListenerTrampoline_2)(double arg0, id arg1, BOOL arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_2 _1bc7x65_wrapListenerBlock_o4flre(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_2 weakSelfBlock = nil;
  _ListenerTrampoline_2 strongSelfBlock = [^void(double arg0, id arg1, BOOL arg2, BOOL * arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_o4flre* args = [[_1bc7x65_BlockArgs_o4flre alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_2)(void * waiter, double arg0, id arg1, BOOL arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_2 _1bc7x65_wrapBlockingBlock_o4flre(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_2, ^void(double arg0, id arg1, BOOL arg2, BOOL * arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_o4flre* args = [[_1bc7x65_BlockArgs_o4flre alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_o4flre* args = [[_1bc7x65_BlockArgs_o4flre alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1k4qrah : NSObject
@property (copy) id block;
@property struct CGRect arg0;
@property struct CGRect arg1;
@property (strong) id arg2;
@property struct _NSRange arg3;
@property BOOL * arg4;
@end
@implementation _1bc7x65_BlockArgs_1k4qrah
@end

typedef void  (^_ListenerTrampoline_3)(struct CGRect arg0, struct CGRect arg1, id arg2, struct _NSRange arg3, BOOL * arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_3 _1bc7x65_wrapListenerBlock_1k4qrah(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_3 weakSelfBlock = nil;
  _ListenerTrampoline_3 strongSelfBlock = [^void(struct CGRect arg0, struct CGRect arg1, id arg2, struct _NSRange arg3, BOOL * arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1k4qrah* args = [[_1bc7x65_BlockArgs_1k4qrah alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_3)(void * waiter, struct CGRect arg0, struct CGRect arg1, id arg2, struct _NSRange arg3, BOOL * arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_3 _1bc7x65_wrapBlockingBlock_1k4qrah(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_3, ^void(struct CGRect arg0, struct CGRect arg1, id arg2, struct _NSRange arg3, BOOL * arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1k4qrah* args = [[_1bc7x65_BlockArgs_1k4qrah alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1k4qrah* args = [[_1bc7x65_BlockArgs_1k4qrah alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_aoc6k0 : NSObject
@property (copy) id block;
@property struct CGRect arg0;
@property BOOL * arg1;
@end
@implementation _1bc7x65_BlockArgs_aoc6k0
@end

typedef void  (^_ListenerTrampoline_4)(struct CGRect arg0, BOOL * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_4 _1bc7x65_wrapListenerBlock_aoc6k0(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_4 weakSelfBlock = nil;
  _ListenerTrampoline_4 strongSelfBlock = [^void(struct CGRect arg0, BOOL * arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_aoc6k0* args = [[_1bc7x65_BlockArgs_aoc6k0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_4)(void * waiter, struct CGRect arg0, BOOL * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_4 _1bc7x65_wrapBlockingBlock_aoc6k0(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_4, ^void(struct CGRect arg0, BOOL * arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_aoc6k0* args = [[_1bc7x65_BlockArgs_aoc6k0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_aoc6k0* args = [[_1bc7x65_BlockArgs_aoc6k0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_r8gdi7 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_r8gdi7
@end

typedef void  (^_ListenerTrampoline_5)(id arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_5 _1bc7x65_wrapListenerBlock_r8gdi7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_5 weakSelfBlock = nil;
  _ListenerTrampoline_5 strongSelfBlock = [^void(id arg0, id arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_r8gdi7* args = [[_1bc7x65_BlockArgs_r8gdi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_5)(void * waiter, id arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_5 _1bc7x65_wrapBlockingBlock_r8gdi7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_5, ^void(id arg0, id arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_r8gdi7* args = [[_1bc7x65_BlockArgs_r8gdi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_r8gdi7* args = [[_1bc7x65_BlockArgs_r8gdi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_14v8ia : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property struct CGPoint arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_14v8ia
@end

typedef void  (^_ListenerTrampoline_6)(id arg0, struct CGPoint arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_6 _1bc7x65_wrapListenerBlock_14v8ia(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_6 weakSelfBlock = nil;
  _ListenerTrampoline_6 strongSelfBlock = [^void(id arg0, struct CGPoint arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_14v8ia* args = [[_1bc7x65_BlockArgs_14v8ia alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_6)(void * waiter, id arg0, struct CGPoint arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_6 _1bc7x65_wrapBlockingBlock_14v8ia(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_6, ^void(id arg0, struct CGPoint arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_14v8ia* args = [[_1bc7x65_BlockArgs_14v8ia alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_14v8ia* args = [[_1bc7x65_BlockArgs_14v8ia alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_pfv6jd : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (strong) id arg1;
@end
@implementation _1bc7x65_BlockArgs_pfv6jd
@end

typedef void  (^_ListenerTrampoline_7)(id arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_7 _1bc7x65_wrapListenerBlock_pfv6jd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_7 weakSelfBlock = nil;
  _ListenerTrampoline_7 strongSelfBlock = [^void(id arg0, id arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_pfv6jd* args = [[_1bc7x65_BlockArgs_pfv6jd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_7)(void * waiter, id arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_7 _1bc7x65_wrapBlockingBlock_pfv6jd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_7, ^void(id arg0, id arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_pfv6jd* args = [[_1bc7x65_BlockArgs_pfv6jd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_pfv6jd* args = [[_1bc7x65_BlockArgs_pfv6jd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_11l3kq6 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property long arg1;
@property struct CGRect arg2;
@end
@implementation _1bc7x65_BlockArgs_11l3kq6
@end

typedef void  (^_ListenerTrampoline_8)(id arg0, long arg1, struct CGRect arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_8 _1bc7x65_wrapListenerBlock_11l3kq6(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_8 weakSelfBlock = nil;
  _ListenerTrampoline_8 strongSelfBlock = [^void(id arg0, long arg1, struct CGRect arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_11l3kq6* args = [[_1bc7x65_BlockArgs_11l3kq6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_8)(void * waiter, id arg0, long arg1, struct CGRect arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_8 _1bc7x65_wrapBlockingBlock_11l3kq6(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_8, ^void(id arg0, long arg1, struct CGRect arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_11l3kq6* args = [[_1bc7x65_BlockArgs_11l3kq6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_11l3kq6* args = [[_1bc7x65_BlockArgs_11l3kq6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1uqbrux : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property BOOL arg1;
@property BOOL * arg2;
@end
@implementation _1bc7x65_BlockArgs_1uqbrux
@end

typedef void  (^_ListenerTrampoline_9)(id arg0, BOOL arg1, BOOL * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_9 _1bc7x65_wrapListenerBlock_1uqbrux(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_9 weakSelfBlock = nil;
  _ListenerTrampoline_9 strongSelfBlock = [^void(id arg0, BOOL arg1, BOOL * arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1uqbrux* args = [[_1bc7x65_BlockArgs_1uqbrux alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_9)(void * waiter, id arg0, BOOL arg1, BOOL * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_9 _1bc7x65_wrapBlockingBlock_1uqbrux(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_9, ^void(id arg0, BOOL arg1, BOOL * arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1uqbrux* args = [[_1bc7x65_BlockArgs_1uqbrux alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1uqbrux* args = [[_1bc7x65_BlockArgs_1uqbrux alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1tv4uax : NSObject
@property (copy) id block;
@property struct _NSRange arg0;
@property (strong) id arg1;
@end
@implementation _1bc7x65_BlockArgs_1tv4uax
@end

typedef void  (^_ListenerTrampoline_10)(struct _NSRange arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_10 _1bc7x65_wrapListenerBlock_1tv4uax(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_10 weakSelfBlock = nil;
  _ListenerTrampoline_10 strongSelfBlock = [^void(struct _NSRange arg0, id arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1tv4uax* args = [[_1bc7x65_BlockArgs_1tv4uax alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_10)(void * waiter, struct _NSRange arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_10 _1bc7x65_wrapBlockingBlock_1tv4uax(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_10, ^void(struct _NSRange arg0, id arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1tv4uax* args = [[_1bc7x65_BlockArgs_1tv4uax alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1tv4uax* args = [[_1bc7x65_BlockArgs_1tv4uax alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_fo7rrt : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property BOOL * arg3;
@end
@implementation _1bc7x65_BlockArgs_fo7rrt
@end

typedef void  (^_ListenerTrampoline_11)(id arg0, id arg1, id arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_11 _1bc7x65_wrapListenerBlock_fo7rrt(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_11 weakSelfBlock = nil;
  _ListenerTrampoline_11 strongSelfBlock = [^void(id arg0, id arg1, id arg2, BOOL * arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fo7rrt* args = [[_1bc7x65_BlockArgs_fo7rrt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_11)(void * waiter, id arg0, id arg1, id arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_11 _1bc7x65_wrapBlockingBlock_fo7rrt(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_11, ^void(id arg0, id arg1, id arg2, BOOL * arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fo7rrt* args = [[_1bc7x65_BlockArgs_fo7rrt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fo7rrt* args = [[_1bc7x65_BlockArgs_fo7rrt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1jff4hs : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property UIDocumentBrowserImportMode arg1;
@end
@implementation _1bc7x65_BlockArgs_1jff4hs
@end

typedef void  (^_ListenerTrampoline_12)(id arg0, UIDocumentBrowserImportMode arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_12 _1bc7x65_wrapListenerBlock_1jff4hs(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_12 weakSelfBlock = nil;
  _ListenerTrampoline_12 strongSelfBlock = [^void(id arg0, UIDocumentBrowserImportMode arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jff4hs* args = [[_1bc7x65_BlockArgs_1jff4hs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_12)(void * waiter, id arg0, UIDocumentBrowserImportMode arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_12 _1bc7x65_wrapBlockingBlock_1jff4hs(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_12, ^void(id arg0, UIDocumentBrowserImportMode arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jff4hs* args = [[_1bc7x65_BlockArgs_1jff4hs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jff4hs* args = [[_1bc7x65_BlockArgs_1jff4hs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1cxqo1i : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (strong) id arg1;
@property struct objc_selector * arg2;
@property UIControlEvents arg3;
@property BOOL * arg4;
@end
@implementation _1bc7x65_BlockArgs_1cxqo1i
@end

typedef void  (^_ListenerTrampoline_13)(id arg0, id arg1, struct objc_selector * arg2, UIControlEvents arg3, BOOL * arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_13 _1bc7x65_wrapListenerBlock_1cxqo1i(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_13 weakSelfBlock = nil;
  _ListenerTrampoline_13 strongSelfBlock = [^void(id arg0, id arg1, struct objc_selector * arg2, UIControlEvents arg3, BOOL * arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1cxqo1i* args = [[_1bc7x65_BlockArgs_1cxqo1i alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_13)(void * waiter, id arg0, id arg1, struct objc_selector * arg2, UIControlEvents arg3, BOOL * arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_13 _1bc7x65_wrapBlockingBlock_1cxqo1i(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_13, ^void(id arg0, id arg1, struct objc_selector * arg2, UIControlEvents arg3, BOOL * arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1cxqo1i* args = [[_1bc7x65_BlockArgs_1cxqo1i alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1cxqo1i* args = [[_1bc7x65_BlockArgs_1cxqo1i alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_6p7ndb : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property BOOL arg1;
@end
@implementation _1bc7x65_BlockArgs_6p7ndb
@end

typedef void  (^_ListenerTrampoline_14)(id arg0, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_14 _1bc7x65_wrapListenerBlock_6p7ndb(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_14 weakSelfBlock = nil;
  _ListenerTrampoline_14 strongSelfBlock = [^void(id arg0, BOOL arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6p7ndb* args = [[_1bc7x65_BlockArgs_6p7ndb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_14)(void * waiter, id arg0, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_14 _1bc7x65_wrapBlockingBlock_6p7ndb(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_14, ^void(id arg0, BOOL arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6p7ndb* args = [[_1bc7x65_BlockArgs_6p7ndb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6p7ndb* args = [[_1bc7x65_BlockArgs_6p7ndb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_13x5jor : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property BOOL arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@end
@implementation _1bc7x65_BlockArgs_13x5jor
@end

typedef void  (^_ListenerTrampoline_15)(id arg0, BOOL arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_15 _1bc7x65_wrapListenerBlock_13x5jor(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_15 weakSelfBlock = nil;
  _ListenerTrampoline_15 strongSelfBlock = [^void(id arg0, BOOL arg1, id arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13x5jor* args = [[_1bc7x65_BlockArgs_13x5jor alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_15)(void * waiter, id arg0, BOOL arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_15 _1bc7x65_wrapBlockingBlock_13x5jor(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_15, ^void(id arg0, BOOL arg1, id arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13x5jor* args = [[_1bc7x65_BlockArgs_13x5jor alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13x5jor* args = [[_1bc7x65_BlockArgs_13x5jor alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_l6dgk2 : NSObject
@property (copy) id block;
@property UIBackgroundFetchResult arg0;
@end
@implementation _1bc7x65_BlockArgs_l6dgk2
@end

typedef void  (^_ListenerTrampoline_16)(UIBackgroundFetchResult arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_16 _1bc7x65_wrapListenerBlock_l6dgk2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_16 weakSelfBlock = nil;
  _ListenerTrampoline_16 strongSelfBlock = [^void(UIBackgroundFetchResult arg0) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_l6dgk2* args = [[_1bc7x65_BlockArgs_l6dgk2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_16)(void * waiter, UIBackgroundFetchResult arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_16 _1bc7x65_wrapBlockingBlock_l6dgk2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_16, ^void(UIBackgroundFetchResult arg0), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_l6dgk2* args = [[_1bc7x65_BlockArgs_l6dgk2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_l6dgk2* args = [[_1bc7x65_BlockArgs_l6dgk2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_o762yo : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (copy) id arg1;
@end
@implementation _1bc7x65_BlockArgs_o762yo
@end

typedef void  (^_ListenerTrampoline_17)(id arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_17 _1bc7x65_wrapListenerBlock_o762yo(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_17 weakSelfBlock = nil;
  _ListenerTrampoline_17 strongSelfBlock = [^void(id arg0, id arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_o762yo* args = [[_1bc7x65_BlockArgs_o762yo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_17)(void * waiter, id arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_17 _1bc7x65_wrapBlockingBlock_o762yo(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_17, ^void(id arg0, id arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_o762yo* args = [[_1bc7x65_BlockArgs_o762yo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_o762yo* args = [[_1bc7x65_BlockArgs_o762yo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_18qun1e : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (strong) id arg1;
@property (copy) id arg2;
@end
@implementation _1bc7x65_BlockArgs_18qun1e
@end

typedef void  (^_ListenerTrampoline_18)(id arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_18 _1bc7x65_wrapListenerBlock_18qun1e(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_18 weakSelfBlock = nil;
  _ListenerTrampoline_18 strongSelfBlock = [^void(id arg0, id arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18qun1e* args = [[_1bc7x65_BlockArgs_18qun1e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_18)(void * waiter, id arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_18 _1bc7x65_wrapBlockingBlock_18qun1e(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_18, ^void(id arg0, id arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18qun1e* args = [[_1bc7x65_BlockArgs_18qun1e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18qun1e* args = [[_1bc7x65_BlockArgs_18qun1e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_rnu2c5 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property BOOL arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_rnu2c5
@end

typedef void  (^_ListenerTrampoline_19)(id arg0, BOOL arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_19 _1bc7x65_wrapListenerBlock_rnu2c5(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_19 weakSelfBlock = nil;
  _ListenerTrampoline_19 strongSelfBlock = [^void(id arg0, BOOL arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_rnu2c5* args = [[_1bc7x65_BlockArgs_rnu2c5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_19)(void * waiter, id arg0, BOOL arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_19 _1bc7x65_wrapBlockingBlock_rnu2c5(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_19, ^void(id arg0, BOOL arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_rnu2c5* args = [[_1bc7x65_BlockArgs_rnu2c5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_rnu2c5* args = [[_1bc7x65_BlockArgs_rnu2c5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_cgf7tp : NSObject
@property (copy) id block;
@property UIViewAnimatingPosition arg0;
@end
@implementation _1bc7x65_BlockArgs_cgf7tp
@end

typedef void  (^_ListenerTrampoline_20)(UIViewAnimatingPosition arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_20 _1bc7x65_wrapListenerBlock_cgf7tp(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_20 weakSelfBlock = nil;
  _ListenerTrampoline_20 strongSelfBlock = [^void(UIViewAnimatingPosition arg0) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_cgf7tp* args = [[_1bc7x65_BlockArgs_cgf7tp alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_20)(void * waiter, UIViewAnimatingPosition arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_20 _1bc7x65_wrapBlockingBlock_cgf7tp(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_20, ^void(UIViewAnimatingPosition arg0), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_cgf7tp* args = [[_1bc7x65_BlockArgs_cgf7tp alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_cgf7tp* args = [[_1bc7x65_BlockArgs_cgf7tp alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1s56lr9 : NSObject
@property (copy) id block;
@property BOOL arg0;
@end
@implementation _1bc7x65_BlockArgs_1s56lr9
@end

typedef void  (^_ListenerTrampoline_21)(BOOL arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_21 _1bc7x65_wrapListenerBlock_1s56lr9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_21 weakSelfBlock = nil;
  _ListenerTrampoline_21 strongSelfBlock = [^void(BOOL arg0) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1s56lr9* args = [[_1bc7x65_BlockArgs_1s56lr9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_21)(void * waiter, BOOL arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_21 _1bc7x65_wrapBlockingBlock_1s56lr9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_21, ^void(BOOL arg0), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1s56lr9* args = [[_1bc7x65_BlockArgs_1s56lr9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1s56lr9* args = [[_1bc7x65_BlockArgs_1s56lr9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_14iqu8t : NSObject
@property (copy) id block;
@property BOOL arg0;
@property BOOL arg1;
@end
@implementation _1bc7x65_BlockArgs_14iqu8t
@end

typedef void  (^_ListenerTrampoline_22)(BOOL arg0, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_22 _1bc7x65_wrapListenerBlock_14iqu8t(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_22 weakSelfBlock = nil;
  _ListenerTrampoline_22 strongSelfBlock = [^void(BOOL arg0, BOOL arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_14iqu8t* args = [[_1bc7x65_BlockArgs_14iqu8t alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_22)(void * waiter, BOOL arg0, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_22 _1bc7x65_wrapBlockingBlock_14iqu8t(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_22, ^void(BOOL arg0, BOOL arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_14iqu8t* args = [[_1bc7x65_BlockArgs_14iqu8t alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_14iqu8t* args = [[_1bc7x65_BlockArgs_14iqu8t alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_v5hmet : NSObject
@property (copy) id block;
@property float arg0;
@end
@implementation _1bc7x65_BlockArgs_v5hmet
@end

typedef void  (^_ListenerTrampoline_23)(float arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_23 _1bc7x65_wrapListenerBlock_v5hmet(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_23 weakSelfBlock = nil;
  _ListenerTrampoline_23 strongSelfBlock = [^void(float arg0) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_v5hmet* args = [[_1bc7x65_BlockArgs_v5hmet alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_23)(void * waiter, float arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_23 _1bc7x65_wrapBlockingBlock_v5hmet(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_23, ^void(float arg0), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_v5hmet* args = [[_1bc7x65_BlockArgs_v5hmet alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_v5hmet* args = [[_1bc7x65_BlockArgs_v5hmet alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_ovsamd : NSObject
@property (copy) id block;
@property void * arg0;
@end
@implementation _1bc7x65_BlockArgs_ovsamd
@end

typedef void  (^_ListenerTrampoline_24)(void * arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_24 _1bc7x65_wrapListenerBlock_ovsamd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_24 weakSelfBlock = nil;
  _ListenerTrampoline_24 strongSelfBlock = [^void(void * arg0) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ovsamd* args = [[_1bc7x65_BlockArgs_ovsamd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_24)(void * waiter, void * arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_24 _1bc7x65_wrapBlockingBlock_ovsamd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_24, ^void(void * arg0), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ovsamd* args = [[_1bc7x65_BlockArgs_ovsamd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ovsamd* args = [[_1bc7x65_BlockArgs_ovsamd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_177)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_ovsamd(id target, void * sel) {
  return ((_ProtocolTrampoline_177)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_f167m6 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@end
@implementation _1bc7x65_BlockArgs_f167m6
@end

typedef void  (^_ListenerTrampoline_25)(id arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_25 _1bc7x65_wrapListenerBlock_f167m6(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_25 weakSelfBlock = nil;
  _ListenerTrampoline_25 strongSelfBlock = [^void(id arg0) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_f167m6* args = [[_1bc7x65_BlockArgs_f167m6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_25)(void * waiter, id arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_25 _1bc7x65_wrapBlockingBlock_f167m6(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_25, ^void(id arg0), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_f167m6* args = [[_1bc7x65_BlockArgs_f167m6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_f167m6* args = [[_1bc7x65_BlockArgs_f167m6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_18v1jvf : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@end
@implementation _1bc7x65_BlockArgs_18v1jvf
@end

typedef void  (^_ListenerTrampoline_26)(void * arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_26 _1bc7x65_wrapListenerBlock_18v1jvf(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_26 weakSelfBlock = nil;
  _ListenerTrampoline_26 strongSelfBlock = [^void(void * arg0, id arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18v1jvf* args = [[_1bc7x65_BlockArgs_18v1jvf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_26)(void * waiter, void * arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_26 _1bc7x65_wrapBlockingBlock_18v1jvf(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_26, ^void(void * arg0, id arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18v1jvf* args = [[_1bc7x65_BlockArgs_18v1jvf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18v1jvf* args = [[_1bc7x65_BlockArgs_18v1jvf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_178)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_18v1jvf(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_178)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_zzthnb : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property BOOL arg2;
@end
@implementation _1bc7x65_BlockArgs_zzthnb
@end

typedef void  (^_ListenerTrampoline_27)(void * arg0, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_27 _1bc7x65_wrapListenerBlock_zzthnb(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_27 weakSelfBlock = nil;
  _ListenerTrampoline_27 strongSelfBlock = [^void(void * arg0, id arg1, BOOL arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zzthnb* args = [[_1bc7x65_BlockArgs_zzthnb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_27)(void * waiter, void * arg0, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_27 _1bc7x65_wrapBlockingBlock_zzthnb(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_27, ^void(void * arg0, id arg1, BOOL arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zzthnb* args = [[_1bc7x65_BlockArgs_zzthnb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zzthnb* args = [[_1bc7x65_BlockArgs_zzthnb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_179)(void * sel, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_zzthnb(id target, void * sel, id arg1, BOOL arg2) {
  return ((_ProtocolTrampoline_179)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_qvcerx : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGContext * arg2;
@end
@implementation _1bc7x65_BlockArgs_qvcerx
@end

typedef void  (^_ListenerTrampoline_28)(void * arg0, id arg1, struct CGContext * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_28 _1bc7x65_wrapListenerBlock_qvcerx(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_28 weakSelfBlock = nil;
  _ListenerTrampoline_28 strongSelfBlock = [^void(void * arg0, id arg1, struct CGContext * arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_qvcerx* args = [[_1bc7x65_BlockArgs_qvcerx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_28)(void * waiter, void * arg0, id arg1, struct CGContext * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_28 _1bc7x65_wrapBlockingBlock_qvcerx(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_28, ^void(void * arg0, id arg1, struct CGContext * arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_qvcerx* args = [[_1bc7x65_BlockArgs_qvcerx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_qvcerx* args = [[_1bc7x65_BlockArgs_qvcerx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_180)(void * sel, id arg1, struct CGContext * arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_qvcerx(id target, void * sel, id arg1, struct CGContext * arg2) {
  return ((_ProtocolTrampoline_180)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_12flqkv : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CATransform3D arg1;
@end
@implementation _1bc7x65_BlockArgs_12flqkv
@end

typedef void  (^_ListenerTrampoline_29)(void * arg0, struct CATransform3D arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_29 _1bc7x65_wrapListenerBlock_12flqkv(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_29 weakSelfBlock = nil;
  _ListenerTrampoline_29 strongSelfBlock = [^void(void * arg0, struct CATransform3D arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_12flqkv* args = [[_1bc7x65_BlockArgs_12flqkv alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_29)(void * waiter, void * arg0, struct CATransform3D arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_29 _1bc7x65_wrapBlockingBlock_12flqkv(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_29, ^void(void * arg0, struct CATransform3D arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_12flqkv* args = [[_1bc7x65_BlockArgs_12flqkv alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_12flqkv* args = [[_1bc7x65_BlockArgs_12flqkv alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_181)(void * sel, struct CATransform3D arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_12flqkv(id target, void * sel, struct CATransform3D arg1) {
  return ((_ProtocolTrampoline_181)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1lznlw3 : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGAffineTransform arg1;
@end
@implementation _1bc7x65_BlockArgs_1lznlw3
@end

typedef void  (^_ListenerTrampoline_30)(void * arg0, struct CGAffineTransform arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_30 _1bc7x65_wrapListenerBlock_1lznlw3(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_30 weakSelfBlock = nil;
  _ListenerTrampoline_30 strongSelfBlock = [^void(void * arg0, struct CGAffineTransform arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1lznlw3* args = [[_1bc7x65_BlockArgs_1lznlw3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_30)(void * waiter, void * arg0, struct CGAffineTransform arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_30 _1bc7x65_wrapBlockingBlock_1lznlw3(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_30, ^void(void * arg0, struct CGAffineTransform arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1lznlw3* args = [[_1bc7x65_BlockArgs_1lznlw3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1lznlw3* args = [[_1bc7x65_BlockArgs_1lznlw3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_182)(void * sel, struct CGAffineTransform arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1lznlw3(id target, void * sel, struct CGAffineTransform arg1) {
  return ((_ProtocolTrampoline_182)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1g6ud1c : NSObject
@property (copy) id block;
@property void * arg0;
@property double arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_1g6ud1c
@end

typedef void  (^_ListenerTrampoline_31)(void * arg0, double arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_31 _1bc7x65_wrapListenerBlock_1g6ud1c(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_31 weakSelfBlock = nil;
  _ListenerTrampoline_31 strongSelfBlock = [^void(void * arg0, double arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1g6ud1c* args = [[_1bc7x65_BlockArgs_1g6ud1c alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_31)(void * waiter, void * arg0, double arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_31 _1bc7x65_wrapBlockingBlock_1g6ud1c(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_31, ^void(void * arg0, double arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1g6ud1c* args = [[_1bc7x65_BlockArgs_1g6ud1c alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1g6ud1c* args = [[_1bc7x65_BlockArgs_1g6ud1c alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_183)(void * sel, double arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1g6ud1c(id target, void * sel, double arg1, id arg2) {
  return ((_ProtocolTrampoline_183)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1bktu2 : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGPoint arg1;
@end
@implementation _1bc7x65_BlockArgs_1bktu2
@end

typedef void  (^_ListenerTrampoline_32)(void * arg0, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_32 _1bc7x65_wrapListenerBlock_1bktu2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_32 weakSelfBlock = nil;
  _ListenerTrampoline_32 strongSelfBlock = [^void(void * arg0, struct CGPoint arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1bktu2* args = [[_1bc7x65_BlockArgs_1bktu2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_32)(void * waiter, void * arg0, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_32 _1bc7x65_wrapBlockingBlock_1bktu2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_32, ^void(void * arg0, struct CGPoint arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1bktu2* args = [[_1bc7x65_BlockArgs_1bktu2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1bktu2* args = [[_1bc7x65_BlockArgs_1bktu2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_184)(void * sel, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1bktu2(id target, void * sel, struct CGPoint arg1) {
  return ((_ProtocolTrampoline_184)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1e49sma : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGRect arg1;
@end
@implementation _1bc7x65_BlockArgs_1e49sma
@end

typedef void  (^_ListenerTrampoline_33)(void * arg0, struct CGRect arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_33 _1bc7x65_wrapListenerBlock_1e49sma(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_33 weakSelfBlock = nil;
  _ListenerTrampoline_33 strongSelfBlock = [^void(void * arg0, struct CGRect arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1e49sma* args = [[_1bc7x65_BlockArgs_1e49sma alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_33)(void * waiter, void * arg0, struct CGRect arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_33 _1bc7x65_wrapBlockingBlock_1e49sma(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_33, ^void(void * arg0, struct CGRect arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1e49sma* args = [[_1bc7x65_BlockArgs_1e49sma alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1e49sma* args = [[_1bc7x65_BlockArgs_1e49sma alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_185)(void * sel, struct CGRect arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1e49sma(id target, void * sel, struct CGRect arg1) {
  return ((_ProtocolTrampoline_185)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1rn6eap : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGSize arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_1rn6eap
@end

typedef void  (^_ListenerTrampoline_34)(void * arg0, struct CGSize arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_34 _1bc7x65_wrapListenerBlock_1rn6eap(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_34 weakSelfBlock = nil;
  _ListenerTrampoline_34 strongSelfBlock = [^void(void * arg0, struct CGSize arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1rn6eap* args = [[_1bc7x65_BlockArgs_1rn6eap alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_34)(void * waiter, void * arg0, struct CGSize arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_34 _1bc7x65_wrapBlockingBlock_1rn6eap(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_34, ^void(void * arg0, struct CGSize arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1rn6eap* args = [[_1bc7x65_BlockArgs_1rn6eap alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1rn6eap* args = [[_1bc7x65_BlockArgs_1rn6eap alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_186)(void * sel, struct CGSize arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1rn6eap(id target, void * sel, struct CGSize arg1, id arg2) {
  return ((_ProtocolTrampoline_186)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_fjrv01 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_fjrv01
@end

typedef void  (^_ListenerTrampoline_35)(void * arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_35 _1bc7x65_wrapListenerBlock_fjrv01(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_35 weakSelfBlock = nil;
  _ListenerTrampoline_35 strongSelfBlock = [^void(void * arg0, id arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fjrv01* args = [[_1bc7x65_BlockArgs_fjrv01 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_35)(void * waiter, void * arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_35 _1bc7x65_wrapBlockingBlock_fjrv01(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_35, ^void(void * arg0, id arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fjrv01* args = [[_1bc7x65_BlockArgs_fjrv01 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fjrv01* args = [[_1bc7x65_BlockArgs_fjrv01 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_187)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_fjrv01(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_187)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_3khjw6 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct objc_selector * arg2;
@property (strong) id arg3;
@end
@implementation _1bc7x65_BlockArgs_3khjw6
@end

typedef void  (^_ListenerTrampoline_36)(void * arg0, id arg1, struct objc_selector * arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_36 _1bc7x65_wrapListenerBlock_3khjw6(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_36 weakSelfBlock = nil;
  _ListenerTrampoline_36 strongSelfBlock = [^void(void * arg0, id arg1, struct objc_selector * arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_3khjw6* args = [[_1bc7x65_BlockArgs_3khjw6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_36)(void * waiter, void * arg0, id arg1, struct objc_selector * arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_36 _1bc7x65_wrapBlockingBlock_3khjw6(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_36, ^void(void * arg0, id arg1, struct objc_selector * arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_3khjw6* args = [[_1bc7x65_BlockArgs_3khjw6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_3khjw6* args = [[_1bc7x65_BlockArgs_3khjw6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_188)(void * sel, id arg1, struct objc_selector * arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_3khjw6(id target, void * sel, id arg1, struct objc_selector * arg2, id arg3) {
  return ((_ProtocolTrampoline_188)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_ayxzy9 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct _NSRange arg2;
@end
@implementation _1bc7x65_BlockArgs_ayxzy9
@end

typedef void  (^_ListenerTrampoline_37)(void * arg0, id arg1, struct _NSRange arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_37 _1bc7x65_wrapListenerBlock_ayxzy9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_37 weakSelfBlock = nil;
  _ListenerTrampoline_37 strongSelfBlock = [^void(void * arg0, id arg1, struct _NSRange arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ayxzy9* args = [[_1bc7x65_BlockArgs_ayxzy9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_37)(void * waiter, void * arg0, id arg1, struct _NSRange arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_37 _1bc7x65_wrapBlockingBlock_ayxzy9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_37, ^void(void * arg0, id arg1, struct _NSRange arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ayxzy9* args = [[_1bc7x65_BlockArgs_ayxzy9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ayxzy9* args = [[_1bc7x65_BlockArgs_ayxzy9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_189)(void * sel, id arg1, struct _NSRange arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_ayxzy9(id target, void * sel, id arg1, struct _NSRange arg2) {
  return ((_ProtocolTrampoline_189)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_wmxylx : NSObject
@property (copy) id block;
@property void * arg0;
@property NSDirectionalRectEdge arg1;
@end
@implementation _1bc7x65_BlockArgs_wmxylx
@end

typedef void  (^_ListenerTrampoline_38)(void * arg0, NSDirectionalRectEdge arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_38 _1bc7x65_wrapListenerBlock_wmxylx(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_38 weakSelfBlock = nil;
  _ListenerTrampoline_38 strongSelfBlock = [^void(void * arg0, NSDirectionalRectEdge arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wmxylx* args = [[_1bc7x65_BlockArgs_wmxylx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_38)(void * waiter, void * arg0, NSDirectionalRectEdge arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_38 _1bc7x65_wrapBlockingBlock_wmxylx(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_38, ^void(void * arg0, NSDirectionalRectEdge arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wmxylx* args = [[_1bc7x65_BlockArgs_wmxylx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wmxylx* args = [[_1bc7x65_BlockArgs_wmxylx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_190)(void * sel, NSDirectionalRectEdge arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_wmxylx(id target, void * sel, NSDirectionalRectEdge arg1) {
  return ((_ProtocolTrampoline_190)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_unr2j3 : NSObject
@property (copy) id block;
@property void * arg0;
@property long arg1;
@end
@implementation _1bc7x65_BlockArgs_unr2j3
@end

typedef void  (^_ListenerTrampoline_39)(void * arg0, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_39 _1bc7x65_wrapListenerBlock_unr2j3(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_39 weakSelfBlock = nil;
  _ListenerTrampoline_39 strongSelfBlock = [^void(void * arg0, long arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_unr2j3* args = [[_1bc7x65_BlockArgs_unr2j3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_39)(void * waiter, void * arg0, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_39 _1bc7x65_wrapBlockingBlock_unr2j3(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_39, ^void(void * arg0, long arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_unr2j3* args = [[_1bc7x65_BlockArgs_unr2j3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_unr2j3* args = [[_1bc7x65_BlockArgs_unr2j3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_191)(void * sel, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_unr2j3(id target, void * sel, long arg1) {
  return ((_ProtocolTrampoline_191)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1453bv9 : NSObject
@property (copy) id block;
@property void * arg0;
@property long arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_1453bv9
@end

typedef void  (^_ListenerTrampoline_40)(void * arg0, long arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_40 _1bc7x65_wrapListenerBlock_1453bv9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_40 weakSelfBlock = nil;
  _ListenerTrampoline_40 strongSelfBlock = [^void(void * arg0, long arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1453bv9* args = [[_1bc7x65_BlockArgs_1453bv9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_40)(void * waiter, void * arg0, long arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_40 _1bc7x65_wrapBlockingBlock_1453bv9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_40, ^void(void * arg0, long arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1453bv9* args = [[_1bc7x65_BlockArgs_1453bv9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1453bv9* args = [[_1bc7x65_BlockArgs_1453bv9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_192)(void * sel, long arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1453bv9(id target, void * sel, long arg1, id arg2) {
  return ((_ProtocolTrampoline_192)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_13mvetb : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGSize arg3;
@end
@implementation _1bc7x65_BlockArgs_13mvetb
@end

typedef void  (^_ListenerTrampoline_41)(void * arg0, id arg1, id arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_41 _1bc7x65_wrapListenerBlock_13mvetb(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_41 weakSelfBlock = nil;
  _ListenerTrampoline_41 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGSize arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13mvetb* args = [[_1bc7x65_BlockArgs_13mvetb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_41)(void * waiter, void * arg0, id arg1, id arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_41 _1bc7x65_wrapBlockingBlock_13mvetb(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_41, ^void(void * arg0, id arg1, id arg2, struct CGSize arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13mvetb* args = [[_1bc7x65_BlockArgs_13mvetb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13mvetb* args = [[_1bc7x65_BlockArgs_13mvetb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_193)(void * sel, id arg1, id arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_13mvetb(id target, void * sel, id arg1, id arg2, struct CGSize arg3) {
  return ((_ProtocolTrampoline_193)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_8acz2h : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property BOOL arg3;
@end
@implementation _1bc7x65_BlockArgs_8acz2h
@end

typedef void  (^_ListenerTrampoline_42)(void * arg0, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_42 _1bc7x65_wrapListenerBlock_8acz2h(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_42 weakSelfBlock = nil;
  _ListenerTrampoline_42 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, BOOL arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_8acz2h* args = [[_1bc7x65_BlockArgs_8acz2h alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_42)(void * waiter, void * arg0, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_42 _1bc7x65_wrapBlockingBlock_8acz2h(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_42, ^void(void * arg0, id arg1, id arg2, BOOL arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_8acz2h* args = [[_1bc7x65_BlockArgs_8acz2h alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_8acz2h* args = [[_1bc7x65_BlockArgs_8acz2h alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_194)(void * sel, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_8acz2h(id target, void * sel, id arg1, id arg2, BOOL arg3) {
  return ((_ProtocolTrampoline_194)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_xt280e : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property UITextAlternativeStyle arg3;
@end
@implementation _1bc7x65_BlockArgs_xt280e
@end

typedef void  (^_ListenerTrampoline_43)(void * arg0, id arg1, id arg2, UITextAlternativeStyle arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_43 _1bc7x65_wrapListenerBlock_xt280e(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_43 weakSelfBlock = nil;
  _ListenerTrampoline_43 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, UITextAlternativeStyle arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xt280e* args = [[_1bc7x65_BlockArgs_xt280e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_43)(void * waiter, void * arg0, id arg1, id arg2, UITextAlternativeStyle arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_43 _1bc7x65_wrapBlockingBlock_xt280e(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_43, ^void(void * arg0, id arg1, id arg2, UITextAlternativeStyle arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xt280e* args = [[_1bc7x65_BlockArgs_xt280e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xt280e* args = [[_1bc7x65_BlockArgs_xt280e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_195)(void * sel, id arg1, id arg2, UITextAlternativeStyle arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_xt280e(id target, void * sel, id arg1, id arg2, UITextAlternativeStyle arg3) {
  return ((_ProtocolTrampoline_195)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_vrkvde : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UIGuidedAccessRestrictionState arg2;
@end
@implementation _1bc7x65_BlockArgs_vrkvde
@end

typedef void  (^_ListenerTrampoline_44)(void * arg0, id arg1, UIGuidedAccessRestrictionState arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_44 _1bc7x65_wrapListenerBlock_vrkvde(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_44 weakSelfBlock = nil;
  _ListenerTrampoline_44 strongSelfBlock = [^void(void * arg0, id arg1, UIGuidedAccessRestrictionState arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_vrkvde* args = [[_1bc7x65_BlockArgs_vrkvde alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_44)(void * waiter, void * arg0, id arg1, UIGuidedAccessRestrictionState arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_44 _1bc7x65_wrapBlockingBlock_vrkvde(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_44, ^void(void * arg0, id arg1, UIGuidedAccessRestrictionState arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_vrkvde* args = [[_1bc7x65_BlockArgs_vrkvde alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_vrkvde* args = [[_1bc7x65_BlockArgs_vrkvde alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_196)(void * sel, id arg1, UIGuidedAccessRestrictionState arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_vrkvde(id target, void * sel, id arg1, UIGuidedAccessRestrictionState arg2) {
  return ((_ProtocolTrampoline_196)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1tz5yf : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@end
@implementation _1bc7x65_BlockArgs_1tz5yf
@end

typedef void  (^_ListenerTrampoline_45)(void * arg0, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_45 _1bc7x65_wrapListenerBlock_1tz5yf(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_45 weakSelfBlock = nil;
  _ListenerTrampoline_45 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1tz5yf* args = [[_1bc7x65_BlockArgs_1tz5yf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_45)(void * waiter, void * arg0, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_45 _1bc7x65_wrapBlockingBlock_1tz5yf(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_45, ^void(void * arg0, id arg1, id arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1tz5yf* args = [[_1bc7x65_BlockArgs_1tz5yf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1tz5yf* args = [[_1bc7x65_BlockArgs_1tz5yf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_197)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1tz5yf(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_197)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_19w094r : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSTextStorageEditActions arg2;
@property struct _NSRange arg3;
@property long arg4;
@end
@implementation _1bc7x65_BlockArgs_19w094r
@end

typedef void  (^_ListenerTrampoline_46)(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_46 _1bc7x65_wrapListenerBlock_19w094r(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_46 weakSelfBlock = nil;
  _ListenerTrampoline_46 strongSelfBlock = [^void(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_19w094r* args = [[_1bc7x65_BlockArgs_19w094r alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_46)(void * waiter, void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_46 _1bc7x65_wrapBlockingBlock_19w094r(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_46, ^void(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_19w094r* args = [[_1bc7x65_BlockArgs_19w094r alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_19w094r* args = [[_1bc7x65_BlockArgs_19w094r alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_198)(void * sel, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_19w094r(id target, void * sel, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4) {
  return ((_ProtocolTrampoline_198)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1ucjyxt : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSTextStorageEditActions arg2;
@property struct _NSRange arg3;
@property long arg4;
@property struct _NSRange arg5;
@end
@implementation _1bc7x65_BlockArgs_1ucjyxt
@end

typedef void  (^_ListenerTrampoline_47)(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_47 _1bc7x65_wrapListenerBlock_1ucjyxt(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_47 weakSelfBlock = nil;
  _ListenerTrampoline_47 strongSelfBlock = [^void(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ucjyxt* args = [[_1bc7x65_BlockArgs_1ucjyxt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_47)(void * waiter, void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_47 _1bc7x65_wrapBlockingBlock_1ucjyxt(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_47, ^void(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ucjyxt* args = [[_1bc7x65_BlockArgs_1ucjyxt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ucjyxt* args = [[_1bc7x65_BlockArgs_1ucjyxt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_199)(void * sel, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1ucjyxt(id target, void * sel, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5) {
  return ((_ProtocolTrampoline_199)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_jk1ljc : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (copy) id arg2;
@end
@implementation _1bc7x65_BlockArgs_jk1ljc
@end

typedef void  (^_ListenerTrampoline_48)(void * arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_48 _1bc7x65_wrapListenerBlock_jk1ljc(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_48 weakSelfBlock = nil;
  _ListenerTrampoline_48 strongSelfBlock = [^void(void * arg0, id arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_jk1ljc* args = [[_1bc7x65_BlockArgs_jk1ljc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_48)(void * waiter, void * arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_48 _1bc7x65_wrapBlockingBlock_jk1ljc(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_48, ^void(void * arg0, id arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_jk1ljc* args = [[_1bc7x65_BlockArgs_jk1ljc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_jk1ljc* args = [[_1bc7x65_BlockArgs_jk1ljc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_200)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_jk1ljc(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_200)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_elgbmd : NSObject
@property (copy) id block;
@property void * arg0;
@property NSWritingDirection arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_elgbmd
@end

typedef void  (^_ListenerTrampoline_49)(void * arg0, NSWritingDirection arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_49 _1bc7x65_wrapListenerBlock_elgbmd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_49 weakSelfBlock = nil;
  _ListenerTrampoline_49 strongSelfBlock = [^void(void * arg0, NSWritingDirection arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_elgbmd* args = [[_1bc7x65_BlockArgs_elgbmd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_49)(void * waiter, void * arg0, NSWritingDirection arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_49 _1bc7x65_wrapBlockingBlock_elgbmd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_49, ^void(void * arg0, NSWritingDirection arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_elgbmd* args = [[_1bc7x65_BlockArgs_elgbmd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_elgbmd* args = [[_1bc7x65_BlockArgs_elgbmd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_201)(void * sel, NSWritingDirection arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_elgbmd(id target, void * sel, NSWritingDirection arg1, id arg2) {
  return ((_ProtocolTrampoline_201)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_wpry4n : NSObject
@property (copy) id block;
@property void * arg0;
@property UIAccessibilityContrast arg1;
@end
@implementation _1bc7x65_BlockArgs_wpry4n
@end

typedef void  (^_ListenerTrampoline_50)(void * arg0, UIAccessibilityContrast arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_50 _1bc7x65_wrapListenerBlock_wpry4n(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_50 weakSelfBlock = nil;
  _ListenerTrampoline_50 strongSelfBlock = [^void(void * arg0, UIAccessibilityContrast arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wpry4n* args = [[_1bc7x65_BlockArgs_wpry4n alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_50)(void * waiter, void * arg0, UIAccessibilityContrast arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_50 _1bc7x65_wrapBlockingBlock_wpry4n(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_50, ^void(void * arg0, UIAccessibilityContrast arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wpry4n* args = [[_1bc7x65_BlockArgs_wpry4n alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wpry4n* args = [[_1bc7x65_BlockArgs_wpry4n alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_202)(void * sel, UIAccessibilityContrast arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_wpry4n(id target, void * sel, UIAccessibilityContrast arg1) {
  return ((_ProtocolTrampoline_202)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1wp3it5 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property long arg2;
@end
@implementation _1bc7x65_BlockArgs_1wp3it5
@end

typedef void  (^_ListenerTrampoline_51)(void * arg0, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_51 _1bc7x65_wrapListenerBlock_1wp3it5(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_51 weakSelfBlock = nil;
  _ListenerTrampoline_51 strongSelfBlock = [^void(void * arg0, id arg1, long arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wp3it5* args = [[_1bc7x65_BlockArgs_1wp3it5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_51)(void * waiter, void * arg0, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_51 _1bc7x65_wrapBlockingBlock_1wp3it5(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_51, ^void(void * arg0, id arg1, long arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wp3it5* args = [[_1bc7x65_BlockArgs_1wp3it5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wp3it5* args = [[_1bc7x65_BlockArgs_1wp3it5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_203)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1wp3it5(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_203)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_ustzvs : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGRect arg2;
@end
@implementation _1bc7x65_BlockArgs_ustzvs
@end

typedef void  (^_ListenerTrampoline_52)(void * arg0, id arg1, struct CGRect arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_52 _1bc7x65_wrapListenerBlock_ustzvs(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_52 weakSelfBlock = nil;
  _ListenerTrampoline_52 strongSelfBlock = [^void(void * arg0, id arg1, struct CGRect arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ustzvs* args = [[_1bc7x65_BlockArgs_ustzvs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_52)(void * waiter, void * arg0, id arg1, struct CGRect arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_52 _1bc7x65_wrapBlockingBlock_ustzvs(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_52, ^void(void * arg0, id arg1, struct CGRect arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ustzvs* args = [[_1bc7x65_BlockArgs_ustzvs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ustzvs* args = [[_1bc7x65_BlockArgs_ustzvs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_204)(void * sel, id arg1, struct CGRect arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_ustzvs(id target, void * sel, id arg1, struct CGRect arg2) {
  return ((_ProtocolTrampoline_204)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_bklti2 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (copy) id arg3;
@end
@implementation _1bc7x65_BlockArgs_bklti2
@end

typedef void  (^_ListenerTrampoline_53)(void * arg0, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_53 _1bc7x65_wrapListenerBlock_bklti2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_53 weakSelfBlock = nil;
  _ListenerTrampoline_53 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_bklti2* args = [[_1bc7x65_BlockArgs_bklti2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_53)(void * waiter, void * arg0, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_53 _1bc7x65_wrapBlockingBlock_bklti2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_53, ^void(void * arg0, id arg1, id arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_bklti2* args = [[_1bc7x65_BlockArgs_bklti2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_bklti2* args = [[_1bc7x65_BlockArgs_bklti2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_205)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_bklti2(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_205)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_l2g8ke : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@property (copy) id arg5;
@end
@implementation _1bc7x65_BlockArgs_l2g8ke
@end

typedef void  (^_ListenerTrampoline_54)(void * arg0, id arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_54 _1bc7x65_wrapListenerBlock_l2g8ke(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_54 weakSelfBlock = nil;
  _ListenerTrampoline_54 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3, id arg4, id arg5) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_l2g8ke* args = [[_1bc7x65_BlockArgs_l2g8ke alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_54)(void * waiter, void * arg0, id arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_54 _1bc7x65_wrapBlockingBlock_l2g8ke(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_54, ^void(void * arg0, id arg1, id arg2, id arg3, id arg4, id arg5), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_l2g8ke* args = [[_1bc7x65_BlockArgs_l2g8ke alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_l2g8ke* args = [[_1bc7x65_BlockArgs_l2g8ke alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_206)(void * sel, id arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_l2g8ke(id target, void * sel, id arg1, id arg2, id arg3, id arg4, id arg5) {
  return ((_ProtocolTrampoline_206)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_xx612k : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property (copy) id arg4;
@end
@implementation _1bc7x65_BlockArgs_xx612k
@end

typedef void  (^_ListenerTrampoline_55)(void * arg0, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_55 _1bc7x65_wrapListenerBlock_xx612k(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_55 weakSelfBlock = nil;
  _ListenerTrampoline_55 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xx612k* args = [[_1bc7x65_BlockArgs_xx612k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_55)(void * waiter, void * arg0, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_55 _1bc7x65_wrapBlockingBlock_xx612k(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_55, ^void(void * arg0, id arg1, id arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xx612k* args = [[_1bc7x65_BlockArgs_xx612k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_xx612k* args = [[_1bc7x65_BlockArgs_xx612k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_207)(void * sel, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_xx612k(id target, void * sel, id arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_207)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1dzhcvo : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UIInterfaceOrientation arg2;
@end
@implementation _1bc7x65_BlockArgs_1dzhcvo
@end

typedef void  (^_ListenerTrampoline_56)(void * arg0, id arg1, UIInterfaceOrientation arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_56 _1bc7x65_wrapListenerBlock_1dzhcvo(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_56 weakSelfBlock = nil;
  _ListenerTrampoline_56 strongSelfBlock = [^void(void * arg0, id arg1, UIInterfaceOrientation arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1dzhcvo* args = [[_1bc7x65_BlockArgs_1dzhcvo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_56)(void * waiter, void * arg0, id arg1, UIInterfaceOrientation arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_56 _1bc7x65_wrapBlockingBlock_1dzhcvo(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_56, ^void(void * arg0, id arg1, UIInterfaceOrientation arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1dzhcvo* args = [[_1bc7x65_BlockArgs_1dzhcvo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1dzhcvo* args = [[_1bc7x65_BlockArgs_1dzhcvo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_208)(void * sel, id arg1, UIInterfaceOrientation arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1dzhcvo(id target, void * sel, id arg1, UIInterfaceOrientation arg2) {
  return ((_ProtocolTrampoline_208)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_z8eyrz : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UIInterfaceOrientation arg2;
@property double arg3;
@end
@implementation _1bc7x65_BlockArgs_z8eyrz
@end

typedef void  (^_ListenerTrampoline_57)(void * arg0, id arg1, UIInterfaceOrientation arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_57 _1bc7x65_wrapListenerBlock_z8eyrz(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_57 weakSelfBlock = nil;
  _ListenerTrampoline_57 strongSelfBlock = [^void(void * arg0, id arg1, UIInterfaceOrientation arg2, double arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_z8eyrz* args = [[_1bc7x65_BlockArgs_z8eyrz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_57)(void * waiter, void * arg0, id arg1, UIInterfaceOrientation arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_57 _1bc7x65_wrapBlockingBlock_z8eyrz(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_57, ^void(void * arg0, id arg1, UIInterfaceOrientation arg2, double arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_z8eyrz* args = [[_1bc7x65_BlockArgs_z8eyrz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_z8eyrz* args = [[_1bc7x65_BlockArgs_z8eyrz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_209)(void * sel, id arg1, UIInterfaceOrientation arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_z8eyrz(id target, void * sel, id arg1, UIInterfaceOrientation arg2, double arg3) {
  return ((_ProtocolTrampoline_209)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_8jfq1p : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@end
@implementation _1bc7x65_BlockArgs_8jfq1p
@end

typedef void  (^_ListenerTrampoline_58)(void * arg0, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_58 _1bc7x65_wrapListenerBlock_8jfq1p(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_58 weakSelfBlock = nil;
  _ListenerTrampoline_58 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_8jfq1p* args = [[_1bc7x65_BlockArgs_8jfq1p alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_58)(void * waiter, void * arg0, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_58 _1bc7x65_wrapBlockingBlock_8jfq1p(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_58, ^void(void * arg0, id arg1, id arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_8jfq1p* args = [[_1bc7x65_BlockArgs_8jfq1p alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_8jfq1p* args = [[_1bc7x65_BlockArgs_8jfq1p alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_210)(void * sel, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_8jfq1p(id target, void * sel, id arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_210)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_zthvms : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct objc_selector * arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@end
@implementation _1bc7x65_BlockArgs_zthvms
@end

typedef void  (^_ListenerTrampoline_59)(void * arg0, id arg1, struct objc_selector * arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_59 _1bc7x65_wrapListenerBlock_zthvms(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_59 weakSelfBlock = nil;
  _ListenerTrampoline_59 strongSelfBlock = [^void(void * arg0, id arg1, struct objc_selector * arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zthvms* args = [[_1bc7x65_BlockArgs_zthvms alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_59)(void * waiter, void * arg0, id arg1, struct objc_selector * arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_59 _1bc7x65_wrapBlockingBlock_zthvms(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_59, ^void(void * arg0, id arg1, struct objc_selector * arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zthvms* args = [[_1bc7x65_BlockArgs_zthvms alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zthvms* args = [[_1bc7x65_BlockArgs_zthvms alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_211)(void * sel, id arg1, struct objc_selector * arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_zthvms(id target, void * sel, id arg1, struct objc_selector * arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_211)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_13vf580 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property struct CGPoint arg4;
@end
@implementation _1bc7x65_BlockArgs_13vf580
@end

typedef void  (^_ListenerTrampoline_60)(void * arg0, id arg1, id arg2, id arg3, struct CGPoint arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_60 _1bc7x65_wrapListenerBlock_13vf580(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_60 weakSelfBlock = nil;
  _ListenerTrampoline_60 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3, struct CGPoint arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13vf580* args = [[_1bc7x65_BlockArgs_13vf580 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_60)(void * waiter, void * arg0, id arg1, id arg2, id arg3, struct CGPoint arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_60 _1bc7x65_wrapBlockingBlock_13vf580(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_60, ^void(void * arg0, id arg1, id arg2, id arg3, struct CGPoint arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13vf580* args = [[_1bc7x65_BlockArgs_13vf580 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_13vf580* args = [[_1bc7x65_BlockArgs_13vf580 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_212)(void * sel, id arg1, id arg2, id arg3, struct CGPoint arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_13vf580(id target, void * sel, id arg1, id arg2, id arg3, struct CGPoint arg4) {
  return ((_ProtocolTrampoline_212)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_9yu383 : NSObject
@property (copy) id block;
@property void * arg0;
@property UIContextMenuInteractionCommitStyle arg1;
@end
@implementation _1bc7x65_BlockArgs_9yu383
@end

typedef void  (^_ListenerTrampoline_61)(void * arg0, UIContextMenuInteractionCommitStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_61 _1bc7x65_wrapListenerBlock_9yu383(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_61 weakSelfBlock = nil;
  _ListenerTrampoline_61 strongSelfBlock = [^void(void * arg0, UIContextMenuInteractionCommitStyle arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_9yu383* args = [[_1bc7x65_BlockArgs_9yu383 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_61)(void * waiter, void * arg0, UIContextMenuInteractionCommitStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_61 _1bc7x65_wrapBlockingBlock_9yu383(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_61, ^void(void * arg0, UIContextMenuInteractionCommitStyle arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_9yu383* args = [[_1bc7x65_BlockArgs_9yu383 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_9yu383* args = [[_1bc7x65_BlockArgs_9yu383 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_213)(void * sel, UIContextMenuInteractionCommitStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_9yu383(id target, void * sel, UIContextMenuInteractionCommitStyle arg1) {
  return ((_ProtocolTrampoline_213)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_k3o9k7 : NSObject
@property (copy) id block;
@property void * arg0;
@property UIDisplayGamut arg1;
@end
@implementation _1bc7x65_BlockArgs_k3o9k7
@end

typedef void  (^_ListenerTrampoline_62)(void * arg0, UIDisplayGamut arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_62 _1bc7x65_wrapListenerBlock_k3o9k7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_62 weakSelfBlock = nil;
  _ListenerTrampoline_62 strongSelfBlock = [^void(void * arg0, UIDisplayGamut arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_k3o9k7* args = [[_1bc7x65_BlockArgs_k3o9k7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_62)(void * waiter, void * arg0, UIDisplayGamut arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_62 _1bc7x65_wrapBlockingBlock_k3o9k7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_62, ^void(void * arg0, UIDisplayGamut arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_k3o9k7* args = [[_1bc7x65_BlockArgs_k3o9k7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_k3o9k7* args = [[_1bc7x65_BlockArgs_k3o9k7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_214)(void * sel, UIDisplayGamut arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_k3o9k7(id target, void * sel, UIDisplayGamut arg1) {
  return ((_ProtocolTrampoline_214)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_zrfj47 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property UIDropOperation arg3;
@end
@implementation _1bc7x65_BlockArgs_zrfj47
@end

typedef void  (^_ListenerTrampoline_63)(void * arg0, id arg1, id arg2, UIDropOperation arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_63 _1bc7x65_wrapListenerBlock_zrfj47(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_63 weakSelfBlock = nil;
  _ListenerTrampoline_63 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, UIDropOperation arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zrfj47* args = [[_1bc7x65_BlockArgs_zrfj47 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_63)(void * waiter, void * arg0, id arg1, id arg2, UIDropOperation arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_63 _1bc7x65_wrapBlockingBlock_zrfj47(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_63, ^void(void * arg0, id arg1, id arg2, UIDropOperation arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zrfj47* args = [[_1bc7x65_BlockArgs_zrfj47 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_zrfj47* args = [[_1bc7x65_BlockArgs_zrfj47 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_215)(void * sel, id arg1, id arg2, UIDropOperation arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_zrfj47(id target, void * sel, id arg1, id arg2, UIDropOperation arg3) {
  return ((_ProtocolTrampoline_215)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_b53a8b : NSObject
@property (copy) id block;
@property void * arg0;
@property UIDropSessionProgressIndicatorStyle arg1;
@end
@implementation _1bc7x65_BlockArgs_b53a8b
@end

typedef void  (^_ListenerTrampoline_64)(void * arg0, UIDropSessionProgressIndicatorStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_64 _1bc7x65_wrapListenerBlock_b53a8b(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_64 weakSelfBlock = nil;
  _ListenerTrampoline_64 strongSelfBlock = [^void(void * arg0, UIDropSessionProgressIndicatorStyle arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_b53a8b* args = [[_1bc7x65_BlockArgs_b53a8b alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_64)(void * waiter, void * arg0, UIDropSessionProgressIndicatorStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_64 _1bc7x65_wrapBlockingBlock_b53a8b(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_64, ^void(void * arg0, UIDropSessionProgressIndicatorStyle arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_b53a8b* args = [[_1bc7x65_BlockArgs_b53a8b alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_b53a8b* args = [[_1bc7x65_BlockArgs_b53a8b alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_216)(void * sel, UIDropSessionProgressIndicatorStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_b53a8b(id target, void * sel, UIDropSessionProgressIndicatorStyle arg1) {
  return ((_ProtocolTrampoline_216)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1ifv5ez : NSObject
@property (copy) id block;
@property void * arg0;
@property UIForceTouchCapability arg1;
@end
@implementation _1bc7x65_BlockArgs_1ifv5ez
@end

typedef void  (^_ListenerTrampoline_65)(void * arg0, UIForceTouchCapability arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_65 _1bc7x65_wrapListenerBlock_1ifv5ez(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_65 weakSelfBlock = nil;
  _ListenerTrampoline_65 strongSelfBlock = [^void(void * arg0, UIForceTouchCapability arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ifv5ez* args = [[_1bc7x65_BlockArgs_1ifv5ez alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_65)(void * waiter, void * arg0, UIForceTouchCapability arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_65 _1bc7x65_wrapBlockingBlock_1ifv5ez(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_65, ^void(void * arg0, UIForceTouchCapability arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ifv5ez* args = [[_1bc7x65_BlockArgs_1ifv5ez alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ifv5ez* args = [[_1bc7x65_BlockArgs_1ifv5ez alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_217)(void * sel, UIForceTouchCapability arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1ifv5ez(id target, void * sel, UIForceTouchCapability arg1) {
  return ((_ProtocolTrampoline_217)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_6h2ktc : NSObject
@property (copy) id block;
@property void * arg0;
@property UIImageDynamicRange arg1;
@end
@implementation _1bc7x65_BlockArgs_6h2ktc
@end

typedef void  (^_ListenerTrampoline_66)(void * arg0, UIImageDynamicRange arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_66 _1bc7x65_wrapListenerBlock_6h2ktc(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_66 weakSelfBlock = nil;
  _ListenerTrampoline_66 strongSelfBlock = [^void(void * arg0, UIImageDynamicRange arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6h2ktc* args = [[_1bc7x65_BlockArgs_6h2ktc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_66)(void * waiter, void * arg0, UIImageDynamicRange arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_66 _1bc7x65_wrapBlockingBlock_6h2ktc(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_66, ^void(void * arg0, UIImageDynamicRange arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6h2ktc* args = [[_1bc7x65_BlockArgs_6h2ktc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6h2ktc* args = [[_1bc7x65_BlockArgs_6h2ktc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_218)(void * sel, UIImageDynamicRange arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_6h2ktc(id target, void * sel, UIImageDynamicRange arg1) {
  return ((_ProtocolTrampoline_218)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1u7ntgr : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGRect arg2;
@property (copy) id arg3;
@end
@implementation _1bc7x65_BlockArgs_1u7ntgr
@end

typedef void  (^_ListenerTrampoline_67)(void * arg0, id arg1, struct CGRect arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_67 _1bc7x65_wrapListenerBlock_1u7ntgr(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_67 weakSelfBlock = nil;
  _ListenerTrampoline_67 strongSelfBlock = [^void(void * arg0, id arg1, struct CGRect arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1u7ntgr* args = [[_1bc7x65_BlockArgs_1u7ntgr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_67)(void * waiter, void * arg0, id arg1, struct CGRect arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_67 _1bc7x65_wrapBlockingBlock_1u7ntgr(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_67, ^void(void * arg0, id arg1, struct CGRect arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1u7ntgr* args = [[_1bc7x65_BlockArgs_1u7ntgr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1u7ntgr* args = [[_1bc7x65_BlockArgs_1u7ntgr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_219)(void * sel, id arg1, struct CGRect arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1u7ntgr(id target, void * sel, id arg1, struct CGRect arg2, id arg3) {
  return ((_ProtocolTrampoline_219)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_y4drw5 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGPoint arg3;
@property (copy) id arg4;
@end
@implementation _1bc7x65_BlockArgs_y4drw5
@end

typedef void  (^_ListenerTrampoline_68)(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_68 _1bc7x65_wrapListenerBlock_y4drw5(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_68 weakSelfBlock = nil;
  _ListenerTrampoline_68 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_y4drw5* args = [[_1bc7x65_BlockArgs_y4drw5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_68)(void * waiter, void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_68 _1bc7x65_wrapBlockingBlock_y4drw5(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_68, ^void(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_y4drw5* args = [[_1bc7x65_BlockArgs_y4drw5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_y4drw5* args = [[_1bc7x65_BlockArgs_y4drw5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_220)(void * sel, id arg1, id arg2, struct CGPoint arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_y4drw5(id target, void * sel, id arg1, id arg2, struct CGPoint arg3, id arg4) {
  return ((_ProtocolTrampoline_220)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_ygwzfa : NSObject
@property (copy) id block;
@property void * arg0;
@property UIKeyboardAppearance arg1;
@end
@implementation _1bc7x65_BlockArgs_ygwzfa
@end

typedef void  (^_ListenerTrampoline_69)(void * arg0, UIKeyboardAppearance arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_69 _1bc7x65_wrapListenerBlock_ygwzfa(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_69 weakSelfBlock = nil;
  _ListenerTrampoline_69 strongSelfBlock = [^void(void * arg0, UIKeyboardAppearance arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ygwzfa* args = [[_1bc7x65_BlockArgs_ygwzfa alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_69)(void * waiter, void * arg0, UIKeyboardAppearance arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_69 _1bc7x65_wrapBlockingBlock_ygwzfa(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_69, ^void(void * arg0, UIKeyboardAppearance arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ygwzfa* args = [[_1bc7x65_BlockArgs_ygwzfa alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ygwzfa* args = [[_1bc7x65_BlockArgs_ygwzfa alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_221)(void * sel, UIKeyboardAppearance arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_ygwzfa(id target, void * sel, UIKeyboardAppearance arg1) {
  return ((_ProtocolTrampoline_221)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_65vlqw : NSObject
@property (copy) id block;
@property void * arg0;
@property UIKeyboardType arg1;
@end
@implementation _1bc7x65_BlockArgs_65vlqw
@end

typedef void  (^_ListenerTrampoline_70)(void * arg0, UIKeyboardType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_70 _1bc7x65_wrapListenerBlock_65vlqw(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_70 weakSelfBlock = nil;
  _ListenerTrampoline_70 strongSelfBlock = [^void(void * arg0, UIKeyboardType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_65vlqw* args = [[_1bc7x65_BlockArgs_65vlqw alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_70)(void * waiter, void * arg0, UIKeyboardType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_70 _1bc7x65_wrapBlockingBlock_65vlqw(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_70, ^void(void * arg0, UIKeyboardType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_65vlqw* args = [[_1bc7x65_BlockArgs_65vlqw alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_65vlqw* args = [[_1bc7x65_BlockArgs_65vlqw alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_222)(void * sel, UIKeyboardType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_65vlqw(id target, void * sel, UIKeyboardType arg1) {
  return ((_ProtocolTrampoline_222)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_4w8ame : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGPoint arg3;
@end
@implementation _1bc7x65_BlockArgs_4w8ame
@end

typedef void  (^_ListenerTrampoline_71)(void * arg0, id arg1, id arg2, struct CGPoint arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_71 _1bc7x65_wrapListenerBlock_4w8ame(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_71 weakSelfBlock = nil;
  _ListenerTrampoline_71 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGPoint arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_4w8ame* args = [[_1bc7x65_BlockArgs_4w8ame alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_71)(void * waiter, void * arg0, id arg1, id arg2, struct CGPoint arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_71 _1bc7x65_wrapBlockingBlock_4w8ame(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_71, ^void(void * arg0, id arg1, id arg2, struct CGPoint arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_4w8ame* args = [[_1bc7x65_BlockArgs_4w8ame alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_4w8ame* args = [[_1bc7x65_BlockArgs_4w8ame alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_223)(void * sel, id arg1, id arg2, struct CGPoint arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_4w8ame(id target, void * sel, id arg1, id arg2, struct CGPoint arg3) {
  return ((_ProtocolTrampoline_223)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_f6bqwx : NSObject
@property (copy) id block;
@property void * arg0;
@property UILegibilityWeight arg1;
@end
@implementation _1bc7x65_BlockArgs_f6bqwx
@end

typedef void  (^_ListenerTrampoline_72)(void * arg0, UILegibilityWeight arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_72 _1bc7x65_wrapListenerBlock_f6bqwx(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_72 weakSelfBlock = nil;
  _ListenerTrampoline_72 strongSelfBlock = [^void(void * arg0, UILegibilityWeight arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_f6bqwx* args = [[_1bc7x65_BlockArgs_f6bqwx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_72)(void * waiter, void * arg0, UILegibilityWeight arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_72 _1bc7x65_wrapBlockingBlock_f6bqwx(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_72, ^void(void * arg0, UILegibilityWeight arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_f6bqwx* args = [[_1bc7x65_BlockArgs_f6bqwx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_f6bqwx* args = [[_1bc7x65_BlockArgs_f6bqwx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_224)(void * sel, UILegibilityWeight arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_f6bqwx(id target, void * sel, UILegibilityWeight arg1) {
  return ((_ProtocolTrampoline_224)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1k3rxc1 : NSObject
@property (copy) id block;
@property void * arg0;
@property UILetterformAwareSizingRule arg1;
@end
@implementation _1bc7x65_BlockArgs_1k3rxc1
@end

typedef void  (^_ListenerTrampoline_73)(void * arg0, UILetterformAwareSizingRule arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_73 _1bc7x65_wrapListenerBlock_1k3rxc1(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_73 weakSelfBlock = nil;
  _ListenerTrampoline_73 strongSelfBlock = [^void(void * arg0, UILetterformAwareSizingRule arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1k3rxc1* args = [[_1bc7x65_BlockArgs_1k3rxc1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_73)(void * waiter, void * arg0, UILetterformAwareSizingRule arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_73 _1bc7x65_wrapBlockingBlock_1k3rxc1(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_73, ^void(void * arg0, UILetterformAwareSizingRule arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1k3rxc1* args = [[_1bc7x65_BlockArgs_1k3rxc1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1k3rxc1* args = [[_1bc7x65_BlockArgs_1k3rxc1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_225)(void * sel, UILetterformAwareSizingRule arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1k3rxc1(id target, void * sel, UILetterformAwareSizingRule arg1) {
  return ((_ProtocolTrampoline_225)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_6nmvtq : NSObject
@property (copy) id block;
@property void * arg0;
@property UIListEnvironment arg1;
@end
@implementation _1bc7x65_BlockArgs_6nmvtq
@end

typedef void  (^_ListenerTrampoline_74)(void * arg0, UIListEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_74 _1bc7x65_wrapListenerBlock_6nmvtq(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_74 weakSelfBlock = nil;
  _ListenerTrampoline_74 strongSelfBlock = [^void(void * arg0, UIListEnvironment arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6nmvtq* args = [[_1bc7x65_BlockArgs_6nmvtq alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_74)(void * waiter, void * arg0, UIListEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_74 _1bc7x65_wrapBlockingBlock_6nmvtq(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_74, ^void(void * arg0, UIListEnvironment arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6nmvtq* args = [[_1bc7x65_BlockArgs_6nmvtq alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_6nmvtq* args = [[_1bc7x65_BlockArgs_6nmvtq alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_226)(void * sel, UIListEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_6nmvtq(id target, void * sel, UIListEnvironment arg1) {
  return ((_ProtocolTrampoline_226)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1lmpkp : NSObject
@property (copy) id block;
@property void * arg0;
@property UIMenuElementAttributes arg1;
@end
@implementation _1bc7x65_BlockArgs_1lmpkp
@end

typedef void  (^_ListenerTrampoline_75)(void * arg0, UIMenuElementAttributes arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_75 _1bc7x65_wrapListenerBlock_1lmpkp(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_75 weakSelfBlock = nil;
  _ListenerTrampoline_75 strongSelfBlock = [^void(void * arg0, UIMenuElementAttributes arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1lmpkp* args = [[_1bc7x65_BlockArgs_1lmpkp alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_75)(void * waiter, void * arg0, UIMenuElementAttributes arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_75 _1bc7x65_wrapBlockingBlock_1lmpkp(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_75, ^void(void * arg0, UIMenuElementAttributes arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1lmpkp* args = [[_1bc7x65_BlockArgs_1lmpkp alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1lmpkp* args = [[_1bc7x65_BlockArgs_1lmpkp alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_227)(void * sel, UIMenuElementAttributes arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1lmpkp(id target, void * sel, UIMenuElementAttributes arg1) {
  return ((_ProtocolTrampoline_227)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_fxi1al : NSObject
@property (copy) id block;
@property void * arg0;
@property UIMenuElementImageVisibility arg1;
@end
@implementation _1bc7x65_BlockArgs_fxi1al
@end

typedef void  (^_ListenerTrampoline_76)(void * arg0, UIMenuElementImageVisibility arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_76 _1bc7x65_wrapListenerBlock_fxi1al(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_76 weakSelfBlock = nil;
  _ListenerTrampoline_76 strongSelfBlock = [^void(void * arg0, UIMenuElementImageVisibility arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fxi1al* args = [[_1bc7x65_BlockArgs_fxi1al alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_76)(void * waiter, void * arg0, UIMenuElementImageVisibility arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_76 _1bc7x65_wrapBlockingBlock_fxi1al(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_76, ^void(void * arg0, UIMenuElementImageVisibility arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fxi1al* args = [[_1bc7x65_BlockArgs_fxi1al alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_fxi1al* args = [[_1bc7x65_BlockArgs_fxi1al alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_228)(void * sel, UIMenuElementImageVisibility arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_fxi1al(id target, void * sel, UIMenuElementImageVisibility arg1) {
  return ((_ProtocolTrampoline_228)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1wqrf61 : NSObject
@property (copy) id block;
@property void * arg0;
@property UIMenuElementRepeatBehavior arg1;
@end
@implementation _1bc7x65_BlockArgs_1wqrf61
@end

typedef void  (^_ListenerTrampoline_77)(void * arg0, UIMenuElementRepeatBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_77 _1bc7x65_wrapListenerBlock_1wqrf61(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_77 weakSelfBlock = nil;
  _ListenerTrampoline_77 strongSelfBlock = [^void(void * arg0, UIMenuElementRepeatBehavior arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wqrf61* args = [[_1bc7x65_BlockArgs_1wqrf61 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_77)(void * waiter, void * arg0, UIMenuElementRepeatBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_77 _1bc7x65_wrapBlockingBlock_1wqrf61(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_77, ^void(void * arg0, UIMenuElementRepeatBehavior arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wqrf61* args = [[_1bc7x65_BlockArgs_1wqrf61 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wqrf61* args = [[_1bc7x65_BlockArgs_1wqrf61 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_229)(void * sel, UIMenuElementRepeatBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1wqrf61(id target, void * sel, UIMenuElementRepeatBehavior arg1) {
  return ((_ProtocolTrampoline_229)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1mm4s9d : NSObject
@property (copy) id block;
@property void * arg0;
@property UIMenuElementState arg1;
@end
@implementation _1bc7x65_BlockArgs_1mm4s9d
@end

typedef void  (^_ListenerTrampoline_78)(void * arg0, UIMenuElementState arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_78 _1bc7x65_wrapListenerBlock_1mm4s9d(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_78 weakSelfBlock = nil;
  _ListenerTrampoline_78 strongSelfBlock = [^void(void * arg0, UIMenuElementState arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1mm4s9d* args = [[_1bc7x65_BlockArgs_1mm4s9d alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_78)(void * waiter, void * arg0, UIMenuElementState arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_78 _1bc7x65_wrapBlockingBlock_1mm4s9d(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_78, ^void(void * arg0, UIMenuElementState arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1mm4s9d* args = [[_1bc7x65_BlockArgs_1mm4s9d alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1mm4s9d* args = [[_1bc7x65_BlockArgs_1mm4s9d alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_230)(void * sel, UIMenuElementState arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1mm4s9d(id target, void * sel, UIMenuElementState arg1) {
  return ((_ProtocolTrampoline_230)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1j3snqt : NSObject
@property (copy) id block;
@property void * arg0;
@property UINSToolbarItemPresentationSize arg1;
@end
@implementation _1bc7x65_BlockArgs_1j3snqt
@end

typedef void  (^_ListenerTrampoline_79)(void * arg0, UINSToolbarItemPresentationSize arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_79 _1bc7x65_wrapListenerBlock_1j3snqt(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_79 weakSelfBlock = nil;
  _ListenerTrampoline_79 strongSelfBlock = [^void(void * arg0, UINSToolbarItemPresentationSize arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1j3snqt* args = [[_1bc7x65_BlockArgs_1j3snqt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_79)(void * waiter, void * arg0, UINSToolbarItemPresentationSize arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_79 _1bc7x65_wrapBlockingBlock_1j3snqt(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_79, ^void(void * arg0, UINSToolbarItemPresentationSize arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1j3snqt* args = [[_1bc7x65_BlockArgs_1j3snqt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1j3snqt* args = [[_1bc7x65_BlockArgs_1j3snqt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_231)(void * sel, UINSToolbarItemPresentationSize arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1j3snqt(id target, void * sel, UINSToolbarItemPresentationSize arg1) {
  return ((_ProtocolTrampoline_231)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_hcu3ph : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property BOOL arg2;
@property (strong) id arg3;
@property BOOL arg4;
@end
@implementation _1bc7x65_BlockArgs_hcu3ph
@end

typedef void  (^_ListenerTrampoline_80)(void * arg0, id arg1, BOOL arg2, id arg3, BOOL arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_80 _1bc7x65_wrapListenerBlock_hcu3ph(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_80 weakSelfBlock = nil;
  _ListenerTrampoline_80 strongSelfBlock = [^void(void * arg0, id arg1, BOOL arg2, id arg3, BOOL arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_hcu3ph* args = [[_1bc7x65_BlockArgs_hcu3ph alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_80)(void * waiter, void * arg0, id arg1, BOOL arg2, id arg3, BOOL arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_80 _1bc7x65_wrapBlockingBlock_hcu3ph(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_80, ^void(void * arg0, id arg1, BOOL arg2, id arg3, BOOL arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_hcu3ph* args = [[_1bc7x65_BlockArgs_hcu3ph alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_hcu3ph* args = [[_1bc7x65_BlockArgs_hcu3ph alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_232)(void * sel, id arg1, BOOL arg2, id arg3, BOOL arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_hcu3ph(id target, void * sel, id arg1, BOOL arg2, id arg3, BOOL arg4) {
  return ((_ProtocolTrampoline_232)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_98c27v : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property long arg2;
@property long arg3;
@end
@implementation _1bc7x65_BlockArgs_98c27v
@end

typedef void  (^_ListenerTrampoline_81)(void * arg0, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_81 _1bc7x65_wrapListenerBlock_98c27v(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_81 weakSelfBlock = nil;
  _ListenerTrampoline_81 strongSelfBlock = [^void(void * arg0, id arg1, long arg2, long arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_98c27v* args = [[_1bc7x65_BlockArgs_98c27v alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_81)(void * waiter, void * arg0, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_81 _1bc7x65_wrapBlockingBlock_98c27v(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_81, ^void(void * arg0, id arg1, long arg2, long arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_98c27v* args = [[_1bc7x65_BlockArgs_98c27v alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_98c27v* args = [[_1bc7x65_BlockArgs_98c27v alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_233)(void * sel, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_98c27v(id target, void * sel, id arg1, long arg2, long arg3) {
  return ((_ProtocolTrampoline_233)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_g5ysnr : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGRect * arg2;
@property id __autoreleasing * arg3;
@end
@implementation _1bc7x65_BlockArgs_g5ysnr
@end

typedef void  (^_ListenerTrampoline_82)(void * arg0, id arg1, struct CGRect * arg2, id * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_82 _1bc7x65_wrapListenerBlock_g5ysnr(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_82 weakSelfBlock = nil;
  _ListenerTrampoline_82 strongSelfBlock = [^void(void * arg0, id arg1, struct CGRect * arg2, id * arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_g5ysnr* args = [[_1bc7x65_BlockArgs_g5ysnr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_82)(void * waiter, void * arg0, id arg1, struct CGRect * arg2, id * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_82 _1bc7x65_wrapBlockingBlock_g5ysnr(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_82, ^void(void * arg0, id arg1, struct CGRect * arg2, id * arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_g5ysnr* args = [[_1bc7x65_BlockArgs_g5ysnr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_g5ysnr* args = [[_1bc7x65_BlockArgs_g5ysnr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_234)(void * sel, id arg1, struct CGRect * arg2, id * arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_g5ysnr(id target, void * sel, id arg1, struct CGRect * arg2, id * arg3) {
  return ((_ProtocolTrampoline_234)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_tcf25t : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UIModalPresentationStyle arg2;
@property (strong) id arg3;
@end
@implementation _1bc7x65_BlockArgs_tcf25t
@end

typedef void  (^_ListenerTrampoline_83)(void * arg0, id arg1, UIModalPresentationStyle arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_83 _1bc7x65_wrapListenerBlock_tcf25t(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_83 weakSelfBlock = nil;
  _ListenerTrampoline_83 strongSelfBlock = [^void(void * arg0, id arg1, UIModalPresentationStyle arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_tcf25t* args = [[_1bc7x65_BlockArgs_tcf25t alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_83)(void * waiter, void * arg0, id arg1, UIModalPresentationStyle arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_83 _1bc7x65_wrapBlockingBlock_tcf25t(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_83, ^void(void * arg0, id arg1, UIModalPresentationStyle arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_tcf25t* args = [[_1bc7x65_BlockArgs_tcf25t alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_tcf25t* args = [[_1bc7x65_BlockArgs_tcf25t alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_235)(void * sel, id arg1, UIModalPresentationStyle arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_tcf25t(id target, void * sel, id arg1, UIModalPresentationStyle arg2, id arg3) {
  return ((_ProtocolTrampoline_235)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_phul3w : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property double arg2;
@property BOOL arg3;
@end
@implementation _1bc7x65_BlockArgs_phul3w
@end

typedef void  (^_ListenerTrampoline_84)(void * arg0, id arg1, double arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_84 _1bc7x65_wrapListenerBlock_phul3w(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_84 weakSelfBlock = nil;
  _ListenerTrampoline_84 strongSelfBlock = [^void(void * arg0, id arg1, double arg2, BOOL arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_phul3w* args = [[_1bc7x65_BlockArgs_phul3w alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_84)(void * waiter, void * arg0, id arg1, double arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_84 _1bc7x65_wrapBlockingBlock_phul3w(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_84, ^void(void * arg0, id arg1, double arg2, BOOL arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_phul3w* args = [[_1bc7x65_BlockArgs_phul3w alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_phul3w* args = [[_1bc7x65_BlockArgs_phul3w alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_236)(void * sel, id arg1, double arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_phul3w(id target, void * sel, id arg1, double arg2, BOOL arg3) {
  return ((_ProtocolTrampoline_236)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_16k97um : NSObject
@property (copy) id block;
@property void * arg0;
@property UIReturnKeyType arg1;
@end
@implementation _1bc7x65_BlockArgs_16k97um
@end

typedef void  (^_ListenerTrampoline_85)(void * arg0, UIReturnKeyType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_85 _1bc7x65_wrapListenerBlock_16k97um(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_85 weakSelfBlock = nil;
  _ListenerTrampoline_85 strongSelfBlock = [^void(void * arg0, UIReturnKeyType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_16k97um* args = [[_1bc7x65_BlockArgs_16k97um alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_85)(void * waiter, void * arg0, UIReturnKeyType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_85 _1bc7x65_wrapBlockingBlock_16k97um(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_85, ^void(void * arg0, UIReturnKeyType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_16k97um* args = [[_1bc7x65_BlockArgs_16k97um alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_16k97um* args = [[_1bc7x65_BlockArgs_16k97um alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_237)(void * sel, UIReturnKeyType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_16k97um(id target, void * sel, UIReturnKeyType arg1) {
  return ((_ProtocolTrampoline_237)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_g764c0 : NSObject
@property (copy) id block;
@property void * arg0;
@property UISceneCaptureState arg1;
@end
@implementation _1bc7x65_BlockArgs_g764c0
@end

typedef void  (^_ListenerTrampoline_86)(void * arg0, UISceneCaptureState arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_86 _1bc7x65_wrapListenerBlock_g764c0(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_86 weakSelfBlock = nil;
  _ListenerTrampoline_86 strongSelfBlock = [^void(void * arg0, UISceneCaptureState arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_g764c0* args = [[_1bc7x65_BlockArgs_g764c0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_86)(void * waiter, void * arg0, UISceneCaptureState arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_86 _1bc7x65_wrapBlockingBlock_g764c0(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_86, ^void(void * arg0, UISceneCaptureState arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_g764c0* args = [[_1bc7x65_BlockArgs_g764c0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_g764c0* args = [[_1bc7x65_BlockArgs_g764c0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_238)(void * sel, UISceneCaptureState arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_g764c0(id target, void * sel, UISceneCaptureState arg1) {
  return ((_ProtocolTrampoline_238)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1y0a88x : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGPoint arg2;
@property struct CGPoint * arg3;
@end
@implementation _1bc7x65_BlockArgs_1y0a88x
@end

typedef void  (^_ListenerTrampoline_87)(void * arg0, id arg1, struct CGPoint arg2, struct CGPoint * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_87 _1bc7x65_wrapListenerBlock_1y0a88x(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_87 weakSelfBlock = nil;
  _ListenerTrampoline_87 strongSelfBlock = [^void(void * arg0, id arg1, struct CGPoint arg2, struct CGPoint * arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1y0a88x* args = [[_1bc7x65_BlockArgs_1y0a88x alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_87)(void * waiter, void * arg0, id arg1, struct CGPoint arg2, struct CGPoint * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_87 _1bc7x65_wrapBlockingBlock_1y0a88x(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_87, ^void(void * arg0, id arg1, struct CGPoint arg2, struct CGPoint * arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1y0a88x* args = [[_1bc7x65_BlockArgs_1y0a88x alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1y0a88x* args = [[_1bc7x65_BlockArgs_1y0a88x alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_239)(void * sel, id arg1, struct CGPoint arg2, struct CGPoint * arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1y0a88x(id target, void * sel, id arg1, struct CGPoint arg2, struct CGPoint * arg3) {
  return ((_ProtocolTrampoline_239)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_gxqm8e : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property double arg3;
@end
@implementation _1bc7x65_BlockArgs_gxqm8e
@end

typedef void  (^_ListenerTrampoline_88)(void * arg0, id arg1, id arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_88 _1bc7x65_wrapListenerBlock_gxqm8e(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_88 weakSelfBlock = nil;
  _ListenerTrampoline_88 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, double arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_gxqm8e* args = [[_1bc7x65_BlockArgs_gxqm8e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_88)(void * waiter, void * arg0, id arg1, id arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_88 _1bc7x65_wrapBlockingBlock_gxqm8e(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_88, ^void(void * arg0, id arg1, id arg2, double arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_gxqm8e* args = [[_1bc7x65_BlockArgs_gxqm8e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_gxqm8e* args = [[_1bc7x65_BlockArgs_gxqm8e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_240)(void * sel, id arg1, id arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_gxqm8e(id target, void * sel, id arg1, id arg2, double arg3) {
  return ((_ProtocolTrampoline_240)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_wu5tg2 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UINavigationItemSearchBarPlacement arg2;
@end
@implementation _1bc7x65_BlockArgs_wu5tg2
@end

typedef void  (^_ListenerTrampoline_89)(void * arg0, id arg1, UINavigationItemSearchBarPlacement arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_89 _1bc7x65_wrapListenerBlock_wu5tg2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_89 weakSelfBlock = nil;
  _ListenerTrampoline_89 strongSelfBlock = [^void(void * arg0, id arg1, UINavigationItemSearchBarPlacement arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wu5tg2* args = [[_1bc7x65_BlockArgs_wu5tg2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_89)(void * waiter, void * arg0, id arg1, UINavigationItemSearchBarPlacement arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_89 _1bc7x65_wrapBlockingBlock_wu5tg2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_89, ^void(void * arg0, id arg1, UINavigationItemSearchBarPlacement arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wu5tg2* args = [[_1bc7x65_BlockArgs_wu5tg2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_wu5tg2* args = [[_1bc7x65_BlockArgs_wu5tg2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_241)(void * sel, id arg1, UINavigationItemSearchBarPlacement arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_wu5tg2(id target, void * sel, id arg1, UINavigationItemSearchBarPlacement arg2) {
  return ((_ProtocolTrampoline_241)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_17x4a9j : NSObject
@property (copy) id block;
@property void * arg0;
@property UISplitViewControllerLayoutEnvironment arg1;
@end
@implementation _1bc7x65_BlockArgs_17x4a9j
@end

typedef void  (^_ListenerTrampoline_90)(void * arg0, UISplitViewControllerLayoutEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_90 _1bc7x65_wrapListenerBlock_17x4a9j(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_90 weakSelfBlock = nil;
  _ListenerTrampoline_90 strongSelfBlock = [^void(void * arg0, UISplitViewControllerLayoutEnvironment arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_17x4a9j* args = [[_1bc7x65_BlockArgs_17x4a9j alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_90)(void * waiter, void * arg0, UISplitViewControllerLayoutEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_90 _1bc7x65_wrapBlockingBlock_17x4a9j(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_90, ^void(void * arg0, UISplitViewControllerLayoutEnvironment arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_17x4a9j* args = [[_1bc7x65_BlockArgs_17x4a9j alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_17x4a9j* args = [[_1bc7x65_BlockArgs_17x4a9j alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_242)(void * sel, UISplitViewControllerLayoutEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_17x4a9j(id target, void * sel, UISplitViewControllerLayoutEnvironment arg1) {
  return ((_ProtocolTrampoline_242)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_hv980a : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UISplitViewControllerColumn arg2;
@end
@implementation _1bc7x65_BlockArgs_hv980a
@end

typedef void  (^_ListenerTrampoline_91)(void * arg0, id arg1, UISplitViewControllerColumn arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_91 _1bc7x65_wrapListenerBlock_hv980a(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_91 weakSelfBlock = nil;
  _ListenerTrampoline_91 strongSelfBlock = [^void(void * arg0, id arg1, UISplitViewControllerColumn arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_hv980a* args = [[_1bc7x65_BlockArgs_hv980a alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_91)(void * waiter, void * arg0, id arg1, UISplitViewControllerColumn arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_91 _1bc7x65_wrapBlockingBlock_hv980a(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_91, ^void(void * arg0, id arg1, UISplitViewControllerColumn arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_hv980a* args = [[_1bc7x65_BlockArgs_hv980a alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_hv980a* args = [[_1bc7x65_BlockArgs_hv980a alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_243)(void * sel, id arg1, UISplitViewControllerColumn arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_hv980a(id target, void * sel, id arg1, UISplitViewControllerColumn arg2) {
  return ((_ProtocolTrampoline_243)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1iqnsiz : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UISplitViewControllerDisplayMode arg2;
@end
@implementation _1bc7x65_BlockArgs_1iqnsiz
@end

typedef void  (^_ListenerTrampoline_92)(void * arg0, id arg1, UISplitViewControllerDisplayMode arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_92 _1bc7x65_wrapListenerBlock_1iqnsiz(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_92 weakSelfBlock = nil;
  _ListenerTrampoline_92 strongSelfBlock = [^void(void * arg0, id arg1, UISplitViewControllerDisplayMode arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1iqnsiz* args = [[_1bc7x65_BlockArgs_1iqnsiz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_92)(void * waiter, void * arg0, id arg1, UISplitViewControllerDisplayMode arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_92 _1bc7x65_wrapBlockingBlock_1iqnsiz(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_92, ^void(void * arg0, id arg1, UISplitViewControllerDisplayMode arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1iqnsiz* args = [[_1bc7x65_BlockArgs_1iqnsiz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1iqnsiz* args = [[_1bc7x65_BlockArgs_1iqnsiz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_244)(void * sel, id arg1, UISplitViewControllerDisplayMode arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1iqnsiz(id target, void * sel, id arg1, UISplitViewControllerDisplayMode arg2) {
  return ((_ProtocolTrampoline_244)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_w40jp9 : NSObject
@property (copy) id block;
@property void * arg0;
@property UITabAccessoryEnvironment arg1;
@end
@implementation _1bc7x65_BlockArgs_w40jp9
@end

typedef void  (^_ListenerTrampoline_93)(void * arg0, UITabAccessoryEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_93 _1bc7x65_wrapListenerBlock_w40jp9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_93 weakSelfBlock = nil;
  _ListenerTrampoline_93 strongSelfBlock = [^void(void * arg0, UITabAccessoryEnvironment arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_w40jp9* args = [[_1bc7x65_BlockArgs_w40jp9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_93)(void * waiter, void * arg0, UITabAccessoryEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_93 _1bc7x65_wrapBlockingBlock_w40jp9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_93, ^void(void * arg0, UITabAccessoryEnvironment arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_w40jp9* args = [[_1bc7x65_BlockArgs_w40jp9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_w40jp9* args = [[_1bc7x65_BlockArgs_w40jp9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_245)(void * sel, UITabAccessoryEnvironment arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_w40jp9(id target, void * sel, UITabAccessoryEnvironment arg1) {
  return ((_ProtocolTrampoline_245)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_m09tr7 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@property (strong) id arg5;
@end
@implementation _1bc7x65_BlockArgs_m09tr7
@end

typedef void  (^_ListenerTrampoline_94)(void * arg0, id arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_94 _1bc7x65_wrapListenerBlock_m09tr7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_94 weakSelfBlock = nil;
  _ListenerTrampoline_94 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3, id arg4, id arg5) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_m09tr7* args = [[_1bc7x65_BlockArgs_m09tr7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_94)(void * waiter, void * arg0, id arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_94 _1bc7x65_wrapBlockingBlock_m09tr7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_94, ^void(void * arg0, id arg1, id arg2, id arg3, id arg4, id arg5), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_m09tr7* args = [[_1bc7x65_BlockArgs_m09tr7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_m09tr7* args = [[_1bc7x65_BlockArgs_m09tr7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_246)(void * sel, id arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_m09tr7(id target, void * sel, id arg1, id arg2, id arg3, id arg4, id arg5) {
  return ((_ProtocolTrampoline_246)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1qqt3t1 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UITableViewCellEditingStyle arg2;
@property (strong) id arg3;
@end
@implementation _1bc7x65_BlockArgs_1qqt3t1
@end

typedef void  (^_ListenerTrampoline_95)(void * arg0, id arg1, UITableViewCellEditingStyle arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_95 _1bc7x65_wrapListenerBlock_1qqt3t1(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_95 weakSelfBlock = nil;
  _ListenerTrampoline_95 strongSelfBlock = [^void(void * arg0, id arg1, UITableViewCellEditingStyle arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1qqt3t1* args = [[_1bc7x65_BlockArgs_1qqt3t1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_95)(void * waiter, void * arg0, id arg1, UITableViewCellEditingStyle arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_95 _1bc7x65_wrapBlockingBlock_1qqt3t1(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_95, ^void(void * arg0, id arg1, UITableViewCellEditingStyle arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1qqt3t1* args = [[_1bc7x65_BlockArgs_1qqt3t1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1qqt3t1* args = [[_1bc7x65_BlockArgs_1qqt3t1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_247)(void * sel, id arg1, UITableViewCellEditingStyle arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1qqt3t1(id target, void * sel, id arg1, UITableViewCellEditingStyle arg2, id arg3) {
  return ((_ProtocolTrampoline_247)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_e6jln7 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property long arg3;
@end
@implementation _1bc7x65_BlockArgs_e6jln7
@end

typedef void  (^_ListenerTrampoline_96)(void * arg0, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_96 _1bc7x65_wrapListenerBlock_e6jln7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_96 weakSelfBlock = nil;
  _ListenerTrampoline_96 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, long arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_e6jln7* args = [[_1bc7x65_BlockArgs_e6jln7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_96)(void * waiter, void * arg0, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_96 _1bc7x65_wrapBlockingBlock_e6jln7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_96, ^void(void * arg0, id arg1, id arg2, long arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_e6jln7* args = [[_1bc7x65_BlockArgs_e6jln7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_e6jln7* args = [[_1bc7x65_BlockArgs_e6jln7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_248)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_e6jln7(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_248)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1l4hxwm : NSObject
@property (copy) id block;
@property void * arg0;
@property (copy) id arg1;
@end
@implementation _1bc7x65_BlockArgs_1l4hxwm
@end

typedef void  (^_ListenerTrampoline_97)(void * arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_97 _1bc7x65_wrapListenerBlock_1l4hxwm(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_97 weakSelfBlock = nil;
  _ListenerTrampoline_97 strongSelfBlock = [^void(void * arg0, id arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1l4hxwm* args = [[_1bc7x65_BlockArgs_1l4hxwm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_97)(void * waiter, void * arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_97 _1bc7x65_wrapBlockingBlock_1l4hxwm(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_97, ^void(void * arg0, id arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1l4hxwm* args = [[_1bc7x65_BlockArgs_1l4hxwm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1l4hxwm* args = [[_1bc7x65_BlockArgs_1l4hxwm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_249)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1l4hxwm(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_249)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1j3gd57 : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextAutocapitalizationType arg1;
@end
@implementation _1bc7x65_BlockArgs_1j3gd57
@end

typedef void  (^_ListenerTrampoline_98)(void * arg0, UITextAutocapitalizationType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_98 _1bc7x65_wrapListenerBlock_1j3gd57(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_98 weakSelfBlock = nil;
  _ListenerTrampoline_98 strongSelfBlock = [^void(void * arg0, UITextAutocapitalizationType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1j3gd57* args = [[_1bc7x65_BlockArgs_1j3gd57 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_98)(void * waiter, void * arg0, UITextAutocapitalizationType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_98 _1bc7x65_wrapBlockingBlock_1j3gd57(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_98, ^void(void * arg0, UITextAutocapitalizationType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1j3gd57* args = [[_1bc7x65_BlockArgs_1j3gd57 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1j3gd57* args = [[_1bc7x65_BlockArgs_1j3gd57 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_250)(void * sel, UITextAutocapitalizationType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1j3gd57(id target, void * sel, UITextAutocapitalizationType arg1) {
  return ((_ProtocolTrampoline_250)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_mqcqqj : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextAutocorrectionType arg1;
@end
@implementation _1bc7x65_BlockArgs_mqcqqj
@end

typedef void  (^_ListenerTrampoline_99)(void * arg0, UITextAutocorrectionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_99 _1bc7x65_wrapListenerBlock_mqcqqj(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_99 weakSelfBlock = nil;
  _ListenerTrampoline_99 strongSelfBlock = [^void(void * arg0, UITextAutocorrectionType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_mqcqqj* args = [[_1bc7x65_BlockArgs_mqcqqj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_99)(void * waiter, void * arg0, UITextAutocorrectionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_99 _1bc7x65_wrapBlockingBlock_mqcqqj(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_99, ^void(void * arg0, UITextAutocorrectionType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_mqcqqj* args = [[_1bc7x65_BlockArgs_mqcqqj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_mqcqqj* args = [[_1bc7x65_BlockArgs_mqcqqj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_251)(void * sel, UITextAutocorrectionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_mqcqqj(id target, void * sel, UITextAutocorrectionType arg1) {
  return ((_ProtocolTrampoline_251)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1gonnvy : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextDragOptions arg1;
@end
@implementation _1bc7x65_BlockArgs_1gonnvy
@end

typedef void  (^_ListenerTrampoline_100)(void * arg0, UITextDragOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_100 _1bc7x65_wrapListenerBlock_1gonnvy(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_100 weakSelfBlock = nil;
  _ListenerTrampoline_100 strongSelfBlock = [^void(void * arg0, UITextDragOptions arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1gonnvy* args = [[_1bc7x65_BlockArgs_1gonnvy alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_100)(void * waiter, void * arg0, UITextDragOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_100 _1bc7x65_wrapBlockingBlock_1gonnvy(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_100, ^void(void * arg0, UITextDragOptions arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1gonnvy* args = [[_1bc7x65_BlockArgs_1gonnvy alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1gonnvy* args = [[_1bc7x65_BlockArgs_1gonnvy alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_252)(void * sel, UITextDragOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1gonnvy(id target, void * sel, UITextDragOptions arg1) {
  return ((_ProtocolTrampoline_252)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_18wmx9i : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UITextFieldDidEndEditingReason arg2;
@end
@implementation _1bc7x65_BlockArgs_18wmx9i
@end

typedef void  (^_ListenerTrampoline_101)(void * arg0, id arg1, UITextFieldDidEndEditingReason arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_101 _1bc7x65_wrapListenerBlock_18wmx9i(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_101 weakSelfBlock = nil;
  _ListenerTrampoline_101 strongSelfBlock = [^void(void * arg0, id arg1, UITextFieldDidEndEditingReason arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18wmx9i* args = [[_1bc7x65_BlockArgs_18wmx9i alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_101)(void * waiter, void * arg0, id arg1, UITextFieldDidEndEditingReason arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_101 _1bc7x65_wrapBlockingBlock_18wmx9i(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_101, ^void(void * arg0, id arg1, UITextFieldDidEndEditingReason arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18wmx9i* args = [[_1bc7x65_BlockArgs_18wmx9i alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18wmx9i* args = [[_1bc7x65_BlockArgs_18wmx9i alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_253)(void * sel, id arg1, UITextFieldDidEndEditingReason arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_18wmx9i(id target, void * sel, id arg1, UITextFieldDidEndEditingReason arg2) {
  return ((_ProtocolTrampoline_253)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1unix69 : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextGrammarCheckingType arg1;
@end
@implementation _1bc7x65_BlockArgs_1unix69
@end

typedef void  (^_ListenerTrampoline_102)(void * arg0, UITextGrammarCheckingType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_102 _1bc7x65_wrapListenerBlock_1unix69(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_102 weakSelfBlock = nil;
  _ListenerTrampoline_102 strongSelfBlock = [^void(void * arg0, UITextGrammarCheckingType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1unix69* args = [[_1bc7x65_BlockArgs_1unix69 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_102)(void * waiter, void * arg0, UITextGrammarCheckingType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_102 _1bc7x65_wrapBlockingBlock_1unix69(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_102, ^void(void * arg0, UITextGrammarCheckingType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1unix69* args = [[_1bc7x65_BlockArgs_1unix69 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1unix69* args = [[_1bc7x65_BlockArgs_1unix69 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_254)(void * sel, UITextGrammarCheckingType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1unix69(id target, void * sel, UITextGrammarCheckingType arg1) {
  return ((_ProtocolTrampoline_254)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_17cibua : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextInlinePredictionType arg1;
@end
@implementation _1bc7x65_BlockArgs_17cibua
@end

typedef void  (^_ListenerTrampoline_103)(void * arg0, UITextInlinePredictionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_103 _1bc7x65_wrapListenerBlock_17cibua(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_103 weakSelfBlock = nil;
  _ListenerTrampoline_103 strongSelfBlock = [^void(void * arg0, UITextInlinePredictionType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_17cibua* args = [[_1bc7x65_BlockArgs_17cibua alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_103)(void * waiter, void * arg0, UITextInlinePredictionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_103 _1bc7x65_wrapBlockingBlock_17cibua(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_103, ^void(void * arg0, UITextInlinePredictionType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_17cibua* args = [[_1bc7x65_BlockArgs_17cibua alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_17cibua* args = [[_1bc7x65_BlockArgs_17cibua alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_255)(void * sel, UITextInlinePredictionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_17cibua(id target, void * sel, UITextInlinePredictionType arg1) {
  return ((_ProtocolTrampoline_255)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1142ncg : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextMathExpressionCompletionType arg1;
@end
@implementation _1bc7x65_BlockArgs_1142ncg
@end

typedef void  (^_ListenerTrampoline_104)(void * arg0, UITextMathExpressionCompletionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_104 _1bc7x65_wrapListenerBlock_1142ncg(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_104 weakSelfBlock = nil;
  _ListenerTrampoline_104 strongSelfBlock = [^void(void * arg0, UITextMathExpressionCompletionType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1142ncg* args = [[_1bc7x65_BlockArgs_1142ncg alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_104)(void * waiter, void * arg0, UITextMathExpressionCompletionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_104 _1bc7x65_wrapBlockingBlock_1142ncg(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_104, ^void(void * arg0, UITextMathExpressionCompletionType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1142ncg* args = [[_1bc7x65_BlockArgs_1142ncg alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1142ncg* args = [[_1bc7x65_BlockArgs_1142ncg alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_256)(void * sel, UITextMathExpressionCompletionType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1142ncg(id target, void * sel, UITextMathExpressionCompletionType arg1) {
  return ((_ProtocolTrampoline_256)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_x8ytla : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property UITextSearchFoundTextStyle arg3;
@end
@implementation _1bc7x65_BlockArgs_x8ytla
@end

typedef void  (^_ListenerTrampoline_105)(void * arg0, id arg1, id arg2, UITextSearchFoundTextStyle arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_105 _1bc7x65_wrapListenerBlock_x8ytla(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_105 weakSelfBlock = nil;
  _ListenerTrampoline_105 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, UITextSearchFoundTextStyle arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_x8ytla* args = [[_1bc7x65_BlockArgs_x8ytla alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_105)(void * waiter, void * arg0, id arg1, id arg2, UITextSearchFoundTextStyle arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_105 _1bc7x65_wrapBlockingBlock_x8ytla(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_105, ^void(void * arg0, id arg1, id arg2, UITextSearchFoundTextStyle arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_x8ytla* args = [[_1bc7x65_BlockArgs_x8ytla alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_x8ytla* args = [[_1bc7x65_BlockArgs_x8ytla alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_257)(void * sel, id arg1, id arg2, UITextSearchFoundTextStyle arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_x8ytla(id target, void * sel, id arg1, id arg2, UITextSearchFoundTextStyle arg3) {
  return ((_ProtocolTrampoline_257)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1jo5fi9 : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextSmartDashesType arg1;
@end
@implementation _1bc7x65_BlockArgs_1jo5fi9
@end

typedef void  (^_ListenerTrampoline_106)(void * arg0, UITextSmartDashesType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_106 _1bc7x65_wrapListenerBlock_1jo5fi9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_106 weakSelfBlock = nil;
  _ListenerTrampoline_106 strongSelfBlock = [^void(void * arg0, UITextSmartDashesType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jo5fi9* args = [[_1bc7x65_BlockArgs_1jo5fi9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_106)(void * waiter, void * arg0, UITextSmartDashesType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_106 _1bc7x65_wrapBlockingBlock_1jo5fi9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_106, ^void(void * arg0, UITextSmartDashesType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jo5fi9* args = [[_1bc7x65_BlockArgs_1jo5fi9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jo5fi9* args = [[_1bc7x65_BlockArgs_1jo5fi9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_258)(void * sel, UITextSmartDashesType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1jo5fi9(id target, void * sel, UITextSmartDashesType arg1) {
  return ((_ProtocolTrampoline_258)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_lk25kr : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextSmartInsertDeleteType arg1;
@end
@implementation _1bc7x65_BlockArgs_lk25kr
@end

typedef void  (^_ListenerTrampoline_107)(void * arg0, UITextSmartInsertDeleteType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_107 _1bc7x65_wrapListenerBlock_lk25kr(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_107 weakSelfBlock = nil;
  _ListenerTrampoline_107 strongSelfBlock = [^void(void * arg0, UITextSmartInsertDeleteType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_lk25kr* args = [[_1bc7x65_BlockArgs_lk25kr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_107)(void * waiter, void * arg0, UITextSmartInsertDeleteType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_107 _1bc7x65_wrapBlockingBlock_lk25kr(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_107, ^void(void * arg0, UITextSmartInsertDeleteType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_lk25kr* args = [[_1bc7x65_BlockArgs_lk25kr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_lk25kr* args = [[_1bc7x65_BlockArgs_lk25kr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_259)(void * sel, UITextSmartInsertDeleteType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_lk25kr(id target, void * sel, UITextSmartInsertDeleteType arg1) {
  return ((_ProtocolTrampoline_259)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1wgfcbu : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextSmartQuotesType arg1;
@end
@implementation _1bc7x65_BlockArgs_1wgfcbu
@end

typedef void  (^_ListenerTrampoline_108)(void * arg0, UITextSmartQuotesType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_108 _1bc7x65_wrapListenerBlock_1wgfcbu(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_108 weakSelfBlock = nil;
  _ListenerTrampoline_108 strongSelfBlock = [^void(void * arg0, UITextSmartQuotesType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wgfcbu* args = [[_1bc7x65_BlockArgs_1wgfcbu alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_108)(void * waiter, void * arg0, UITextSmartQuotesType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_108 _1bc7x65_wrapBlockingBlock_1wgfcbu(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_108, ^void(void * arg0, UITextSmartQuotesType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wgfcbu* args = [[_1bc7x65_BlockArgs_1wgfcbu alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1wgfcbu* args = [[_1bc7x65_BlockArgs_1wgfcbu alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_260)(void * sel, UITextSmartQuotesType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1wgfcbu(id target, void * sel, UITextSmartQuotesType arg1) {
  return ((_ProtocolTrampoline_260)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_87wnoc : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextSpellCheckingType arg1;
@end
@implementation _1bc7x65_BlockArgs_87wnoc
@end

typedef void  (^_ListenerTrampoline_109)(void * arg0, UITextSpellCheckingType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_109 _1bc7x65_wrapListenerBlock_87wnoc(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_109 weakSelfBlock = nil;
  _ListenerTrampoline_109 strongSelfBlock = [^void(void * arg0, UITextSpellCheckingType arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_87wnoc* args = [[_1bc7x65_BlockArgs_87wnoc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_109)(void * waiter, void * arg0, UITextSpellCheckingType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_109 _1bc7x65_wrapBlockingBlock_87wnoc(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_109, ^void(void * arg0, UITextSpellCheckingType arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_87wnoc* args = [[_1bc7x65_BlockArgs_87wnoc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_87wnoc* args = [[_1bc7x65_BlockArgs_87wnoc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_261)(void * sel, UITextSpellCheckingType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_87wnoc(id target, void * sel, UITextSpellCheckingType arg1) {
  return ((_ProtocolTrampoline_261)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1hk7a7s : NSObject
@property (copy) id block;
@property void * arg0;
@property UITextStorageDirection arg1;
@end
@implementation _1bc7x65_BlockArgs_1hk7a7s
@end

typedef void  (^_ListenerTrampoline_110)(void * arg0, UITextStorageDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_110 _1bc7x65_wrapListenerBlock_1hk7a7s(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_110 weakSelfBlock = nil;
  _ListenerTrampoline_110 strongSelfBlock = [^void(void * arg0, UITextStorageDirection arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1hk7a7s* args = [[_1bc7x65_BlockArgs_1hk7a7s alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_110)(void * waiter, void * arg0, UITextStorageDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_110 _1bc7x65_wrapBlockingBlock_1hk7a7s(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_110, ^void(void * arg0, UITextStorageDirection arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1hk7a7s* args = [[_1bc7x65_BlockArgs_1hk7a7s alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1hk7a7s* args = [[_1bc7x65_BlockArgs_1hk7a7s alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_262)(void * sel, UITextStorageDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1hk7a7s(id target, void * sel, UITextStorageDirection arg1) {
  return ((_ProtocolTrampoline_262)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1nlyfpt : NSObject
@property (copy) id block;
@property void * arg0;
@property UITraitEnvironmentLayoutDirection arg1;
@end
@implementation _1bc7x65_BlockArgs_1nlyfpt
@end

typedef void  (^_ListenerTrampoline_111)(void * arg0, UITraitEnvironmentLayoutDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_111 _1bc7x65_wrapListenerBlock_1nlyfpt(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_111 weakSelfBlock = nil;
  _ListenerTrampoline_111 strongSelfBlock = [^void(void * arg0, UITraitEnvironmentLayoutDirection arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1nlyfpt* args = [[_1bc7x65_BlockArgs_1nlyfpt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_111)(void * waiter, void * arg0, UITraitEnvironmentLayoutDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_111 _1bc7x65_wrapBlockingBlock_1nlyfpt(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_111, ^void(void * arg0, UITraitEnvironmentLayoutDirection arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1nlyfpt* args = [[_1bc7x65_BlockArgs_1nlyfpt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1nlyfpt* args = [[_1bc7x65_BlockArgs_1nlyfpt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_263)(void * sel, UITraitEnvironmentLayoutDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1nlyfpt(id target, void * sel, UITraitEnvironmentLayoutDirection arg1) {
  return ((_ProtocolTrampoline_263)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_c30qzr : NSObject
@property (copy) id block;
@property void * arg0;
@property UIUserInterfaceActiveAppearance arg1;
@end
@implementation _1bc7x65_BlockArgs_c30qzr
@end

typedef void  (^_ListenerTrampoline_112)(void * arg0, UIUserInterfaceActiveAppearance arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_112 _1bc7x65_wrapListenerBlock_c30qzr(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_112 weakSelfBlock = nil;
  _ListenerTrampoline_112 strongSelfBlock = [^void(void * arg0, UIUserInterfaceActiveAppearance arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_c30qzr* args = [[_1bc7x65_BlockArgs_c30qzr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_112)(void * waiter, void * arg0, UIUserInterfaceActiveAppearance arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_112 _1bc7x65_wrapBlockingBlock_c30qzr(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_112, ^void(void * arg0, UIUserInterfaceActiveAppearance arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_c30qzr* args = [[_1bc7x65_BlockArgs_c30qzr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_c30qzr* args = [[_1bc7x65_BlockArgs_c30qzr alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_264)(void * sel, UIUserInterfaceActiveAppearance arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_c30qzr(id target, void * sel, UIUserInterfaceActiveAppearance arg1) {
  return ((_ProtocolTrampoline_264)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_i9yv41 : NSObject
@property (copy) id block;
@property void * arg0;
@property UIUserInterfaceIdiom arg1;
@end
@implementation _1bc7x65_BlockArgs_i9yv41
@end

typedef void  (^_ListenerTrampoline_113)(void * arg0, UIUserInterfaceIdiom arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_113 _1bc7x65_wrapListenerBlock_i9yv41(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_113 weakSelfBlock = nil;
  _ListenerTrampoline_113 strongSelfBlock = [^void(void * arg0, UIUserInterfaceIdiom arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_i9yv41* args = [[_1bc7x65_BlockArgs_i9yv41 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_113)(void * waiter, void * arg0, UIUserInterfaceIdiom arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_113 _1bc7x65_wrapBlockingBlock_i9yv41(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_113, ^void(void * arg0, UIUserInterfaceIdiom arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_i9yv41* args = [[_1bc7x65_BlockArgs_i9yv41 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_i9yv41* args = [[_1bc7x65_BlockArgs_i9yv41 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_265)(void * sel, UIUserInterfaceIdiom arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_i9yv41(id target, void * sel, UIUserInterfaceIdiom arg1) {
  return ((_ProtocolTrampoline_265)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1f63hfj : NSObject
@property (copy) id block;
@property void * arg0;
@property UIUserInterfaceLevel arg1;
@end
@implementation _1bc7x65_BlockArgs_1f63hfj
@end

typedef void  (^_ListenerTrampoline_114)(void * arg0, UIUserInterfaceLevel arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_114 _1bc7x65_wrapListenerBlock_1f63hfj(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_114 weakSelfBlock = nil;
  _ListenerTrampoline_114 strongSelfBlock = [^void(void * arg0, UIUserInterfaceLevel arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1f63hfj* args = [[_1bc7x65_BlockArgs_1f63hfj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_114)(void * waiter, void * arg0, UIUserInterfaceLevel arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_114 _1bc7x65_wrapBlockingBlock_1f63hfj(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_114, ^void(void * arg0, UIUserInterfaceLevel arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1f63hfj* args = [[_1bc7x65_BlockArgs_1f63hfj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1f63hfj* args = [[_1bc7x65_BlockArgs_1f63hfj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_266)(void * sel, UIUserInterfaceLevel arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1f63hfj(id target, void * sel, UIUserInterfaceLevel arg1) {
  return ((_ProtocolTrampoline_266)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1ehkefo : NSObject
@property (copy) id block;
@property void * arg0;
@property UIUserInterfaceSizeClass arg1;
@end
@implementation _1bc7x65_BlockArgs_1ehkefo
@end

typedef void  (^_ListenerTrampoline_115)(void * arg0, UIUserInterfaceSizeClass arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_115 _1bc7x65_wrapListenerBlock_1ehkefo(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_115 weakSelfBlock = nil;
  _ListenerTrampoline_115 strongSelfBlock = [^void(void * arg0, UIUserInterfaceSizeClass arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ehkefo* args = [[_1bc7x65_BlockArgs_1ehkefo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_115)(void * waiter, void * arg0, UIUserInterfaceSizeClass arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_115 _1bc7x65_wrapBlockingBlock_1ehkefo(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_115, ^void(void * arg0, UIUserInterfaceSizeClass arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ehkefo* args = [[_1bc7x65_BlockArgs_1ehkefo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ehkefo* args = [[_1bc7x65_BlockArgs_1ehkefo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_267)(void * sel, UIUserInterfaceSizeClass arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1ehkefo(id target, void * sel, UIUserInterfaceSizeClass arg1) {
  return ((_ProtocolTrampoline_267)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_rfcn96 : NSObject
@property (copy) id block;
@property void * arg0;
@property UIUserInterfaceStyle arg1;
@end
@implementation _1bc7x65_BlockArgs_rfcn96
@end

typedef void  (^_ListenerTrampoline_116)(void * arg0, UIUserInterfaceStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_116 _1bc7x65_wrapListenerBlock_rfcn96(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_116 weakSelfBlock = nil;
  _ListenerTrampoline_116 strongSelfBlock = [^void(void * arg0, UIUserInterfaceStyle arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_rfcn96* args = [[_1bc7x65_BlockArgs_rfcn96 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_116)(void * waiter, void * arg0, UIUserInterfaceStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_116 _1bc7x65_wrapBlockingBlock_rfcn96(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_116, ^void(void * arg0, UIUserInterfaceStyle arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_rfcn96* args = [[_1bc7x65_BlockArgs_rfcn96 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_rfcn96* args = [[_1bc7x65_BlockArgs_rfcn96 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_268)(void * sel, UIUserInterfaceStyle arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_rfcn96(id target, void * sel, UIUserInterfaceStyle arg1) {
  return ((_ProtocolTrampoline_268)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1o8zrhx : NSObject
@property (copy) id block;
@property void * arg0;
@property UIViewAnimatingPosition arg1;
@end
@implementation _1bc7x65_BlockArgs_1o8zrhx
@end

typedef void  (^_ListenerTrampoline_117)(void * arg0, UIViewAnimatingPosition arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_117 _1bc7x65_wrapListenerBlock_1o8zrhx(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_117 weakSelfBlock = nil;
  _ListenerTrampoline_117 strongSelfBlock = [^void(void * arg0, UIViewAnimatingPosition arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1o8zrhx* args = [[_1bc7x65_BlockArgs_1o8zrhx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_117)(void * waiter, void * arg0, UIViewAnimatingPosition arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_117 _1bc7x65_wrapBlockingBlock_1o8zrhx(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_117, ^void(void * arg0, UIViewAnimatingPosition arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1o8zrhx* args = [[_1bc7x65_BlockArgs_1o8zrhx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1o8zrhx* args = [[_1bc7x65_BlockArgs_1o8zrhx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_269)(void * sel, UIViewAnimatingPosition arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1o8zrhx(id target, void * sel, UIViewAnimatingPosition arg1) {
  return ((_ProtocolTrampoline_269)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_ynx60k : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property UIInterfaceOrientation arg3;
@property (strong) id arg4;
@end
@implementation _1bc7x65_BlockArgs_ynx60k
@end

typedef void  (^_ListenerTrampoline_118)(void * arg0, id arg1, id arg2, UIInterfaceOrientation arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_118 _1bc7x65_wrapListenerBlock_ynx60k(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_118 weakSelfBlock = nil;
  _ListenerTrampoline_118 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, UIInterfaceOrientation arg3, id arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ynx60k* args = [[_1bc7x65_BlockArgs_ynx60k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_118)(void * waiter, void * arg0, id arg1, id arg2, UIInterfaceOrientation arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_118 _1bc7x65_wrapBlockingBlock_ynx60k(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_118, ^void(void * arg0, id arg1, id arg2, UIInterfaceOrientation arg3, id arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ynx60k* args = [[_1bc7x65_BlockArgs_ynx60k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ynx60k* args = [[_1bc7x65_BlockArgs_ynx60k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_270)(void * sel, id arg1, id arg2, UIInterfaceOrientation arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_ynx60k(id target, void * sel, id arg1, id arg2, UIInterfaceOrientation arg3, id arg4) {
  return ((_ProtocolTrampoline_270)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_16m0vek : NSObject
@property (copy) id block;
@property void * arg0;
@property UIWritingToolsBehavior arg1;
@end
@implementation _1bc7x65_BlockArgs_16m0vek
@end

typedef void  (^_ListenerTrampoline_119)(void * arg0, UIWritingToolsBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_119 _1bc7x65_wrapListenerBlock_16m0vek(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_119 weakSelfBlock = nil;
  _ListenerTrampoline_119 strongSelfBlock = [^void(void * arg0, UIWritingToolsBehavior arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_16m0vek* args = [[_1bc7x65_BlockArgs_16m0vek alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_119)(void * waiter, void * arg0, UIWritingToolsBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_119 _1bc7x65_wrapBlockingBlock_16m0vek(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_119, ^void(void * arg0, UIWritingToolsBehavior arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_16m0vek* args = [[_1bc7x65_BlockArgs_16m0vek alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_16m0vek* args = [[_1bc7x65_BlockArgs_16m0vek alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_271)(void * sel, UIWritingToolsBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_16m0vek(id target, void * sel, UIWritingToolsBehavior arg1) {
  return ((_ProtocolTrampoline_271)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1jo11bz : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGPoint arg2;
@property (copy) id arg3;
@end
@implementation _1bc7x65_BlockArgs_1jo11bz
@end

typedef void  (^_ListenerTrampoline_120)(void * arg0, id arg1, struct CGPoint arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_120 _1bc7x65_wrapListenerBlock_1jo11bz(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_120 weakSelfBlock = nil;
  _ListenerTrampoline_120 strongSelfBlock = [^void(void * arg0, id arg1, struct CGPoint arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jo11bz* args = [[_1bc7x65_BlockArgs_1jo11bz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_120)(void * waiter, void * arg0, id arg1, struct CGPoint arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_120 _1bc7x65_wrapBlockingBlock_1jo11bz(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_120, ^void(void * arg0, id arg1, struct CGPoint arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jo11bz* args = [[_1bc7x65_BlockArgs_1jo11bz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1jo11bz* args = [[_1bc7x65_BlockArgs_1jo11bz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_272)(void * sel, id arg1, struct CGPoint arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1jo11bz(id target, void * sel, id arg1, struct CGPoint arg2, id arg3) {
  return ((_ProtocolTrampoline_272)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1mifnam : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct _NSRange arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@property UIWritingToolsCoordinatorTextReplacementReason arg5;
@property (strong) id arg6;
@property (copy) id arg7;
@end
@implementation _1bc7x65_BlockArgs_1mifnam
@end

typedef void  (^_ListenerTrampoline_121)(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4, UIWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_121 _1bc7x65_wrapListenerBlock_1mifnam(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_121 weakSelfBlock = nil;
  _ListenerTrampoline_121 strongSelfBlock = [^void(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4, UIWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1mifnam* args = [[_1bc7x65_BlockArgs_1mifnam alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      args.arg6 = arg6;
      args.arg7 = arg7;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_121)(void * waiter, void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4, UIWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_121 _1bc7x65_wrapBlockingBlock_1mifnam(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_121, ^void(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4, UIWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1mifnam* args = [[_1bc7x65_BlockArgs_1mifnam alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      args.arg6 = arg6;
      args.arg7 = arg7;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1mifnam* args = [[_1bc7x65_BlockArgs_1mifnam alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      args.arg6 = arg6;
      args.arg7 = arg7;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_273)(void * sel, id arg1, struct _NSRange arg2, id arg3, id arg4, UIWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1mifnam(id target, void * sel, id arg1, struct _NSRange arg2, id arg3, id arg4, UIWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7) {
  return ((_ProtocolTrampoline_273)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6, arg7);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1oetkgs : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct _NSRange arg2;
@property (strong) id arg3;
@property (copy) id arg4;
@end
@implementation _1bc7x65_BlockArgs_1oetkgs
@end

typedef void  (^_ListenerTrampoline_122)(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_122 _1bc7x65_wrapListenerBlock_1oetkgs(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_122 weakSelfBlock = nil;
  _ListenerTrampoline_122 strongSelfBlock = [^void(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1oetkgs* args = [[_1bc7x65_BlockArgs_1oetkgs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_122)(void * waiter, void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_122 _1bc7x65_wrapBlockingBlock_1oetkgs(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_122, ^void(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1oetkgs* args = [[_1bc7x65_BlockArgs_1oetkgs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1oetkgs* args = [[_1bc7x65_BlockArgs_1oetkgs alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_274)(void * sel, id arg1, struct _NSRange arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1oetkgs(id target, void * sel, id arg1, struct _NSRange arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_274)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1ls7i4u : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UIWritingToolsCoordinatorContextScope arg2;
@property (copy) id arg3;
@end
@implementation _1bc7x65_BlockArgs_1ls7i4u
@end

typedef void  (^_ListenerTrampoline_123)(void * arg0, id arg1, UIWritingToolsCoordinatorContextScope arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_123 _1bc7x65_wrapListenerBlock_1ls7i4u(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_123 weakSelfBlock = nil;
  _ListenerTrampoline_123 strongSelfBlock = [^void(void * arg0, id arg1, UIWritingToolsCoordinatorContextScope arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ls7i4u* args = [[_1bc7x65_BlockArgs_1ls7i4u alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_123)(void * waiter, void * arg0, id arg1, UIWritingToolsCoordinatorContextScope arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_123 _1bc7x65_wrapBlockingBlock_1ls7i4u(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_123, ^void(void * arg0, id arg1, UIWritingToolsCoordinatorContextScope arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ls7i4u* args = [[_1bc7x65_BlockArgs_1ls7i4u alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ls7i4u* args = [[_1bc7x65_BlockArgs_1ls7i4u alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_275)(void * sel, id arg1, UIWritingToolsCoordinatorContextScope arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1ls7i4u(id target, void * sel, id arg1, UIWritingToolsCoordinatorContextScope arg2, id arg3) {
  return ((_ProtocolTrampoline_275)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_112fwzu : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UIWritingToolsCoordinatorState arg2;
@property (copy) id arg3;
@end
@implementation _1bc7x65_BlockArgs_112fwzu
@end

typedef void  (^_ListenerTrampoline_124)(void * arg0, id arg1, UIWritingToolsCoordinatorState arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_124 _1bc7x65_wrapListenerBlock_112fwzu(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_124 weakSelfBlock = nil;
  _ListenerTrampoline_124 strongSelfBlock = [^void(void * arg0, id arg1, UIWritingToolsCoordinatorState arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_112fwzu* args = [[_1bc7x65_BlockArgs_112fwzu alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_124)(void * waiter, void * arg0, id arg1, UIWritingToolsCoordinatorState arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_124 _1bc7x65_wrapBlockingBlock_112fwzu(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_124, ^void(void * arg0, id arg1, UIWritingToolsCoordinatorState arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_112fwzu* args = [[_1bc7x65_BlockArgs_112fwzu alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_112fwzu* args = [[_1bc7x65_BlockArgs_112fwzu alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_276)(void * sel, id arg1, UIWritingToolsCoordinatorState arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_112fwzu(id target, void * sel, id arg1, UIWritingToolsCoordinatorState arg2, id arg3) {
  return ((_ProtocolTrampoline_276)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1sxwkju : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UIWritingToolsCoordinatorTextAnimation arg2;
@property struct _NSRange arg3;
@property (strong) id arg4;
@property UIWritingToolsCoordinatorTextDecoration arg5;
@property (copy) id arg6;
@end
@implementation _1bc7x65_BlockArgs_1sxwkju
@end

typedef void  (^_ListenerTrampoline_125)(void * arg0, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, UIWritingToolsCoordinatorTextDecoration arg5, id arg6);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_125 _1bc7x65_wrapListenerBlock_1sxwkju(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_125 weakSelfBlock = nil;
  _ListenerTrampoline_125 strongSelfBlock = [^void(void * arg0, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, UIWritingToolsCoordinatorTextDecoration arg5, id arg6) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1sxwkju* args = [[_1bc7x65_BlockArgs_1sxwkju alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      args.arg6 = arg6;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_125)(void * waiter, void * arg0, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, UIWritingToolsCoordinatorTextDecoration arg5, id arg6);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_125 _1bc7x65_wrapBlockingBlock_1sxwkju(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_125, ^void(void * arg0, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, UIWritingToolsCoordinatorTextDecoration arg5, id arg6), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1sxwkju* args = [[_1bc7x65_BlockArgs_1sxwkju alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      args.arg6 = arg6;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1sxwkju* args = [[_1bc7x65_BlockArgs_1sxwkju alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      args.arg6 = arg6;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_277)(void * sel, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, UIWritingToolsCoordinatorTextDecoration arg5, id arg6);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1sxwkju(id target, void * sel, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, UIWritingToolsCoordinatorTextDecoration arg5, id arg6) {
  return ((_ProtocolTrampoline_277)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1q671ww : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property UIWritingToolsCoordinatorTextAnimation arg2;
@property struct _NSRange arg3;
@property (strong) id arg4;
@property (copy) id arg5;
@end
@implementation _1bc7x65_BlockArgs_1q671ww
@end

typedef void  (^_ListenerTrampoline_126)(void * arg0, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_126 _1bc7x65_wrapListenerBlock_1q671ww(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_126 weakSelfBlock = nil;
  _ListenerTrampoline_126 strongSelfBlock = [^void(void * arg0, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1q671ww* args = [[_1bc7x65_BlockArgs_1q671ww alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_126)(void * waiter, void * arg0, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_126 _1bc7x65_wrapBlockingBlock_1q671ww(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_126, ^void(void * arg0, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1q671ww* args = [[_1bc7x65_BlockArgs_1q671ww alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1q671ww* args = [[_1bc7x65_BlockArgs_1q671ww alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      args.arg4 = arg4;
      args.arg5 = arg5;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_278)(void * sel, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1q671ww(id target, void * sel, id arg1, UIWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5) {
  return ((_ProtocolTrampoline_278)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1ceqvf1 : NSObject
@property (copy) id block;
@property void * arg0;
@property UIWritingToolsResultOptions arg1;
@end
@implementation _1bc7x65_BlockArgs_1ceqvf1
@end

typedef void  (^_ListenerTrampoline_127)(void * arg0, UIWritingToolsResultOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_127 _1bc7x65_wrapListenerBlock_1ceqvf1(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_127 weakSelfBlock = nil;
  _ListenerTrampoline_127 strongSelfBlock = [^void(void * arg0, UIWritingToolsResultOptions arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ceqvf1* args = [[_1bc7x65_BlockArgs_1ceqvf1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_127)(void * waiter, void * arg0, UIWritingToolsResultOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_127 _1bc7x65_wrapBlockingBlock_1ceqvf1(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_127, ^void(void * arg0, UIWritingToolsResultOptions arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ceqvf1* args = [[_1bc7x65_BlockArgs_1ceqvf1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1ceqvf1* args = [[_1bc7x65_BlockArgs_1ceqvf1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_279)(void * sel, UIWritingToolsResultOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1ceqvf1(id target, void * sel, UIWritingToolsResultOptions arg1) {
  return ((_ProtocolTrampoline_279)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_10lndml : NSObject
@property (copy) id block;
@property void * arg0;
@property BOOL arg1;
@end
@implementation _1bc7x65_BlockArgs_10lndml
@end

typedef void  (^_ListenerTrampoline_128)(void * arg0, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_128 _1bc7x65_wrapListenerBlock_10lndml(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_128 weakSelfBlock = nil;
  _ListenerTrampoline_128 strongSelfBlock = [^void(void * arg0, BOOL arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_10lndml* args = [[_1bc7x65_BlockArgs_10lndml alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_128)(void * waiter, void * arg0, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_128 _1bc7x65_wrapBlockingBlock_10lndml(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_128, ^void(void * arg0, BOOL arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_10lndml* args = [[_1bc7x65_BlockArgs_10lndml alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_10lndml* args = [[_1bc7x65_BlockArgs_10lndml alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_280)(void * sel, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_10lndml(id target, void * sel, BOOL arg1) {
  return ((_ProtocolTrampoline_280)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_18sfmo2 : NSObject
@property (copy) id block;
@property void * arg0;
@property double arg1;
@end
@implementation _1bc7x65_BlockArgs_18sfmo2
@end

typedef void  (^_ListenerTrampoline_129)(void * arg0, double arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_129 _1bc7x65_wrapListenerBlock_18sfmo2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_129 weakSelfBlock = nil;
  _ListenerTrampoline_129 strongSelfBlock = [^void(void * arg0, double arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18sfmo2* args = [[_1bc7x65_BlockArgs_18sfmo2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_129)(void * waiter, void * arg0, double arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_129 _1bc7x65_wrapBlockingBlock_18sfmo2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_129, ^void(void * arg0, double arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18sfmo2* args = [[_1bc7x65_BlockArgs_18sfmo2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18sfmo2* args = [[_1bc7x65_BlockArgs_18sfmo2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_281)(void * sel, double arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_18sfmo2(id target, void * sel, double arg1) {
  return ((_ProtocolTrampoline_281)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1fcaigd : NSObject
@property (copy) id block;
@property void * arg0;
@property float arg1;
@end
@implementation _1bc7x65_BlockArgs_1fcaigd
@end

typedef void  (^_ListenerTrampoline_130)(void * arg0, float arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_130 _1bc7x65_wrapListenerBlock_1fcaigd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_130 weakSelfBlock = nil;
  _ListenerTrampoline_130 strongSelfBlock = [^void(void * arg0, float arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1fcaigd* args = [[_1bc7x65_BlockArgs_1fcaigd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_130)(void * waiter, void * arg0, float arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_130 _1bc7x65_wrapBlockingBlock_1fcaigd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_130, ^void(void * arg0, float arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1fcaigd* args = [[_1bc7x65_BlockArgs_1fcaigd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1fcaigd* args = [[_1bc7x65_BlockArgs_1fcaigd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_282)(void * sel, float arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1fcaigd(id target, void * sel, float arg1) {
  return ((_ProtocolTrampoline_282)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_1bbqgd5 : NSObject
@property (copy) id block;
@property void * arg0;
@property (copy) id arg1;
@property double arg2;
@end
@implementation _1bc7x65_BlockArgs_1bbqgd5
@end

typedef void  (^_ListenerTrampoline_131)(void * arg0, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_131 _1bc7x65_wrapListenerBlock_1bbqgd5(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_131 weakSelfBlock = nil;
  _ListenerTrampoline_131 strongSelfBlock = [^void(void * arg0, id arg1, double arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1bbqgd5* args = [[_1bc7x65_BlockArgs_1bbqgd5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_131)(void * waiter, void * arg0, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_131 _1bc7x65_wrapBlockingBlock_1bbqgd5(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_131, ^void(void * arg0, id arg1, double arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1bbqgd5* args = [[_1bc7x65_BlockArgs_1bbqgd5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_1bbqgd5* args = [[_1bc7x65_BlockArgs_1bbqgd5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_283)(void * sel, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_1bbqgd5(id target, void * sel, id arg1, double arg2) {
  return ((_ProtocolTrampoline_283)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_7dzmi7 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSStringEnumerationOptions arg2;
@property (copy) id arg3;
@end
@implementation _1bc7x65_BlockArgs_7dzmi7
@end

typedef void  (^_ListenerTrampoline_132)(void * arg0, id arg1, NSStringEnumerationOptions arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_132 _1bc7x65_wrapListenerBlock_7dzmi7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_132 weakSelfBlock = nil;
  _ListenerTrampoline_132 strongSelfBlock = [^void(void * arg0, id arg1, NSStringEnumerationOptions arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_7dzmi7* args = [[_1bc7x65_BlockArgs_7dzmi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_132)(void * waiter, void * arg0, id arg1, NSStringEnumerationOptions arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_132 _1bc7x65_wrapBlockingBlock_7dzmi7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_132, ^void(void * arg0, id arg1, NSStringEnumerationOptions arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_7dzmi7* args = [[_1bc7x65_BlockArgs_7dzmi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_7dzmi7* args = [[_1bc7x65_BlockArgs_7dzmi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_284)(void * sel, id arg1, NSStringEnumerationOptions arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_7dzmi7(id target, void * sel, id arg1, NSStringEnumerationOptions arg2, id arg3) {
  return ((_ProtocolTrampoline_284)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_18jmq2k : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property BOOL arg2;
@property (copy) id arg3;
@end
@implementation _1bc7x65_BlockArgs_18jmq2k
@end

typedef void  (^_ListenerTrampoline_133)(void * arg0, id arg1, BOOL arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_133 _1bc7x65_wrapListenerBlock_18jmq2k(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_133 weakSelfBlock = nil;
  _ListenerTrampoline_133 strongSelfBlock = [^void(void * arg0, id arg1, BOOL arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18jmq2k* args = [[_1bc7x65_BlockArgs_18jmq2k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_133)(void * waiter, void * arg0, id arg1, BOOL arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_133 _1bc7x65_wrapBlockingBlock_18jmq2k(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_133, ^void(void * arg0, id arg1, BOOL arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18jmq2k* args = [[_1bc7x65_BlockArgs_18jmq2k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_18jmq2k* args = [[_1bc7x65_BlockArgs_18jmq2k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_285)(void * sel, id arg1, BOOL arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_18jmq2k(id target, void * sel, id arg1, BOOL arg2, id arg3) {
  return ((_ProtocolTrampoline_285)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_ve6f9k : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property double arg2;
@end
@implementation _1bc7x65_BlockArgs_ve6f9k
@end

typedef void  (^_ListenerTrampoline_134)(void * arg0, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_134 _1bc7x65_wrapListenerBlock_ve6f9k(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_134 weakSelfBlock = nil;
  _ListenerTrampoline_134 strongSelfBlock = [^void(void * arg0, id arg1, double arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ve6f9k* args = [[_1bc7x65_BlockArgs_ve6f9k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_134)(void * waiter, void * arg0, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_134 _1bc7x65_wrapBlockingBlock_ve6f9k(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_134, ^void(void * arg0, id arg1, double arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ve6f9k* args = [[_1bc7x65_BlockArgs_ve6f9k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_ve6f9k* args = [[_1bc7x65_BlockArgs_ve6f9k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_286)(void * sel, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_ve6f9k(id target, void * sel, id arg1, double arg2) {
  return ((_ProtocolTrampoline_286)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_dpfojo : NSObject
@property (copy) id block;
@property void * arg0;
@property struct objc_selector * arg1;
@property (strong) id arg2;
@end
@implementation _1bc7x65_BlockArgs_dpfojo
@end

typedef void  (^_ListenerTrampoline_135)(void * arg0, struct objc_selector * arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_135 _1bc7x65_wrapListenerBlock_dpfojo(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_135 weakSelfBlock = nil;
  _ListenerTrampoline_135 strongSelfBlock = [^void(void * arg0, struct objc_selector * arg1, id arg2) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_dpfojo* args = [[_1bc7x65_BlockArgs_dpfojo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_135)(void * waiter, void * arg0, struct objc_selector * arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_135 _1bc7x65_wrapBlockingBlock_dpfojo(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_135, ^void(void * arg0, struct objc_selector * arg1, id arg2), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_dpfojo* args = [[_1bc7x65_BlockArgs_dpfojo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_dpfojo* args = [[_1bc7x65_BlockArgs_dpfojo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_287)(void * sel, struct objc_selector * arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_dpfojo(id target, void * sel, struct objc_selector * arg1, id arg2) {
  return ((_ProtocolTrampoline_287)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_incuey : NSObject
@property (copy) id block;
@property void * arg0;
@property struct objc_selector * arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@end
@implementation _1bc7x65_BlockArgs_incuey
@end

typedef void  (^_ListenerTrampoline_136)(void * arg0, struct objc_selector * arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_136 _1bc7x65_wrapListenerBlock_incuey(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_136 weakSelfBlock = nil;
  _ListenerTrampoline_136 strongSelfBlock = [^void(void * arg0, struct objc_selector * arg1, id arg2, id arg3) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_incuey* args = [[_1bc7x65_BlockArgs_incuey alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_136)(void * waiter, void * arg0, struct objc_selector * arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_136 _1bc7x65_wrapBlockingBlock_incuey(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_136, ^void(void * arg0, struct objc_selector * arg1, id arg2, id arg3), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_incuey* args = [[_1bc7x65_BlockArgs_incuey alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_incuey* args = [[_1bc7x65_BlockArgs_incuey alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_288)(void * sel, struct objc_selector * arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1bc7x65_protocolTrampoline_incuey(id target, void * sel, struct objc_selector * arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_288)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1bc7x65_BlockArgs_t8l8el : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property BOOL * arg1;
@end
@implementation _1bc7x65_BlockArgs_t8l8el
@end

typedef void  (^_ListenerTrampoline_137)(id arg0, BOOL * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_137 _1bc7x65_wrapListenerBlock_t8l8el(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_137 weakSelfBlock = nil;
  _ListenerTrampoline_137 strongSelfBlock = [^void(id arg0, BOOL * arg1) {
    @autoreleasepool {
      _1bc7x65_BlockArgs_t8l8el* args = [[_1bc7x65_BlockArgs_t8l8el alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_137)(void * waiter, id arg0, BOOL * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_137 _1bc7x65_wrapBlockingBlock_t8l8el(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_137, ^void(id arg0, BOOL * arg1), {
    @autoreleasepool {
      _1bc7x65_BlockArgs_t8l8el* args = [[_1bc7x65_BlockArgs_t8l8el alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1bc7x65_BlockArgs_t8l8el* args = [[_1bc7x65_BlockArgs_t8l8el alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef id  (^_ProtocolTrampoline_289)(void * sel, id arg1, NSTextContentManagerEnumerationOptions arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1dxsa0d(id target, void * sel, id arg1, NSTextContentManagerEnumerationOptions arg2, id arg3) {
  return ((_ProtocolTrampoline_289)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_290)(void * sel, unsigned long arg1, unsigned long arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_9b3h4v(id target, void * sel, unsigned long arg1, unsigned long arg2) {
  return ((_ProtocolTrampoline_290)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_291)(void * sel, id arg1, id arg2, struct CGRect arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1l4smki(id target, void * sel, id arg1, id arg2, struct CGRect arg3) {
  return ((_ProtocolTrampoline_291)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_292)(void * sel, id arg1, id arg2, struct objc_selector * arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_g285me(id target, void * sel, id arg1, id arg2, struct objc_selector * arg3) {
  return ((_ProtocolTrampoline_292)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_293)(void * sel, id arg1, struct objc_selector * arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_wyrm70(id target, void * sel, id arg1, struct objc_selector * arg2) {
  return ((_ProtocolTrampoline_293)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_294)(void * sel, id arg1, UINavigationControllerOperation arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_1cbct6m(id target, void * sel, id arg1, UINavigationControllerOperation arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_294)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_295)(void * sel, long arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_rb7anl(id target, void * sel, long arg1, id arg2) {
  return ((_ProtocolTrampoline_295)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_296)(void * sel, struct _NSZone * arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1bc7x65_protocolTrampoline_18nsem0(id target, void * sel, struct _NSZone * arg1) {
  return ((_ProtocolTrampoline_296)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAccelerometerDelegate(void) { return @protocol(UIAccelerometerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAccessibilityContainerDataTable(void) { return @protocol(UIAccessibilityContainerDataTable); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAccessibilityContainerDataTableCell(void) { return @protocol(UIAccessibilityContainerDataTableCell); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAccessibilityContentSizeCategoryImageAdjusting(void) { return @protocol(UIAccessibilityContentSizeCategoryImageAdjusting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAccessibilityIdentification(void) { return @protocol(UIAccessibilityIdentification); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAccessibilityReadingContent(void) { return @protocol(UIAccessibilityReadingContent); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIActionSheetDelegate(void) { return @protocol(UIActionSheetDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIActivityItemSource(void) { return @protocol(UIActivityItemSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIActivityItemsConfigurationProviding(void) { return @protocol(UIActivityItemsConfigurationProviding); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIActivityItemsConfigurationReading(void) { return @protocol(UIActivityItemsConfigurationReading); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAdaptivePresentationControllerDelegate(void) { return @protocol(UIAdaptivePresentationControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAlertViewDelegate(void) { return @protocol(UIAlertViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAppearance(void) { return @protocol(UIAppearance); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIAppearanceContainer(void) { return @protocol(UIAppearanceContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIApplicationDelegate(void) { return @protocol(UIApplicationDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIBarPositioning(void) { return @protocol(UIBarPositioning); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIBarPositioningDelegate(void) { return @protocol(UIBarPositioningDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICGFloatTraitDefinition(void) { return @protocol(UICGFloatTraitDefinition); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICalendarSelectionMultiDateDelegate(void) { return @protocol(UICalendarSelectionMultiDateDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICalendarSelectionSingleDateDelegate(void) { return @protocol(UICalendarSelectionSingleDateDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICalendarSelectionWeekOfYearDelegate(void) { return @protocol(UICalendarSelectionWeekOfYearDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICalendarViewDelegate(void) { return @protocol(UICalendarViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICloudSharingControllerDelegate(void) { return @protocol(UICloudSharingControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDataSource(void) { return @protocol(UICollectionViewDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDataSourcePrefetching(void) { return @protocol(UICollectionViewDataSourcePrefetching); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDelegate(void) { return @protocol(UICollectionViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDelegateFlowLayout(void) { return @protocol(UICollectionViewDelegateFlowLayout); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDragDelegate(void) { return @protocol(UICollectionViewDragDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDropCoordinator(void) { return @protocol(UICollectionViewDropCoordinator); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDropDelegate(void) { return @protocol(UICollectionViewDropDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDropItem(void) { return @protocol(UICollectionViewDropItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollectionViewDropPlaceholderContext(void) { return @protocol(UICollectionViewDropPlaceholderContext); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICollisionBehaviorDelegate(void) { return @protocol(UICollisionBehaviorDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIColorPickerViewControllerDelegate(void) { return @protocol(UIColorPickerViewControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIConfigurationState(void) { return @protocol(UIConfigurationState); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIContentConfiguration(void) { return @protocol(UIContentConfiguration); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIContentContainer(void) { return @protocol(UIContentContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIContentSizeCategoryAdjusting(void) { return @protocol(UIContentSizeCategoryAdjusting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIContentView(void) { return @protocol(UIContentView); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIContextMenuInteractionAnimating(void) { return @protocol(UIContextMenuInteractionAnimating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIContextMenuInteractionCommitAnimating(void) { return @protocol(UIContextMenuInteractionCommitAnimating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIContextMenuInteractionDelegate(void) { return @protocol(UIContextMenuInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UICoordinateSpace(void) { return @protocol(UICoordinateSpace); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDataSourceModelAssociation(void) { return @protocol(UIDataSourceModelAssociation); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDataSourceTranslating(void) { return @protocol(UIDataSourceTranslating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDocumentBrowserViewControllerDelegate(void) { return @protocol(UIDocumentBrowserViewControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDocumentInteractionControllerDelegate(void) { return @protocol(UIDocumentInteractionControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDocumentMenuDelegate(void) { return @protocol(UIDocumentMenuDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDocumentPickerDelegate(void) { return @protocol(UIDocumentPickerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDragAnimating(void) { return @protocol(UIDragAnimating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDragDropSession(void) { return @protocol(UIDragDropSession); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDragInteractionDelegate(void) { return @protocol(UIDragInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDragSession(void) { return @protocol(UIDragSession); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDropInteractionDelegate(void) { return @protocol(UIDropInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDropSession(void) { return @protocol(UIDropSession); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDynamicAnimatorDelegate(void) { return @protocol(UIDynamicAnimatorDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIDynamicItem(void) { return @protocol(UIDynamicItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIEditMenuInteractionAnimating(void) { return @protocol(UIEditMenuInteractionAnimating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIEditMenuInteractionDelegate(void) { return @protocol(UIEditMenuInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIFindInteractionDelegate(void) { return @protocol(UIFindInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIFocusAnimationContext(void) { return @protocol(UIFocusAnimationContext); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIFocusDebuggerOutput(void) { return @protocol(UIFocusDebuggerOutput); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIFocusEnvironment(void) { return @protocol(UIFocusEnvironment); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIFocusItem(void) { return @protocol(UIFocusItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIFocusItemContainer(void) { return @protocol(UIFocusItemContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIFocusItemScrollableContainer(void) { return @protocol(UIFocusItemScrollableContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIFontPickerViewControllerDelegate(void) { return @protocol(UIFontPickerViewControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIGestureRecognizerDelegate(void) { return @protocol(UIGestureRecognizerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIGuidedAccessRestrictionDelegate(void) { return @protocol(UIGuidedAccessRestrictionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIHoverEffect(void) { return @protocol(UIHoverEffect); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIImagePickerControllerDelegate(void) { return @protocol(UIImagePickerControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIIndirectScribbleInteractionDelegate(void) { return @protocol(UIIndirectScribbleInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIInputViewAudioFeedback(void) { return @protocol(UIInputViewAudioFeedback); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIInteraction(void) { return @protocol(UIInteraction); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIItemProviderPresentationSizeProviding(void) { return @protocol(UIItemProviderPresentationSizeProviding); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIItemProviderReadingAugmentationDesignating(void) { return @protocol(UIItemProviderReadingAugmentationDesignating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIItemProviderReadingAugmentationProviding(void) { return @protocol(UIItemProviderReadingAugmentationProviding); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIKeyInput(void) { return @protocol(UIKeyInput); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UILargeContentViewerInteractionDelegate(void) { return @protocol(UILargeContentViewerInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UILargeContentViewerItem(void) { return @protocol(UILargeContentViewerItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UILayoutGuideAspectFitting(void) { return @protocol(UILayoutGuideAspectFitting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UILayoutSupport(void) { return @protocol(UILayoutSupport); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UILetterformAwareAdjusting(void) { return @protocol(UILetterformAwareAdjusting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UILookToDictateCapable(void) { return @protocol(UILookToDictateCapable); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIMenuBuilder(void) { return @protocol(UIMenuBuilder); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIMenuLeaf(void) { return @protocol(UIMenuLeaf); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIMutableTraits(void) { return @protocol(UIMutableTraits); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UINSIntegerTraitDefinition(void) { return @protocol(UINSIntegerTraitDefinition); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UINavigationBarDelegate(void) { return @protocol(UINavigationBarDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UINavigationControllerDelegate(void) { return @protocol(UINavigationControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UINavigationItemRenameDelegate(void) { return @protocol(UINavigationItemRenameDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIObjectRestoration(void) { return @protocol(UIObjectRestoration); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIObjectTraitDefinition(void) { return @protocol(UIObjectTraitDefinition); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPageControlProgressDelegate(void) { return @protocol(UIPageControlProgressDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPageControlTimerProgressDelegate(void) { return @protocol(UIPageControlTimerProgressDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPageViewControllerDataSource(void) { return @protocol(UIPageViewControllerDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPageViewControllerDelegate(void) { return @protocol(UIPageViewControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPasteConfigurationSupporting(void) { return @protocol(UIPasteConfigurationSupporting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPencilInteractionDelegate(void) { return @protocol(UIPencilInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPickerViewAccessibilityDelegate(void) { return @protocol(UIPickerViewAccessibilityDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPickerViewDataSource(void) { return @protocol(UIPickerViewDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPickerViewDelegate(void) { return @protocol(UIPickerViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPointerInteractionAnimating(void) { return @protocol(UIPointerInteractionAnimating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPointerInteractionDelegate(void) { return @protocol(UIPointerInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPopoverBackgroundViewMethods(void) { return @protocol(UIPopoverBackgroundViewMethods); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPopoverControllerDelegate(void) { return @protocol(UIPopoverControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPopoverPresentationControllerDelegate(void) { return @protocol(UIPopoverPresentationControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPopoverPresentationControllerSourceItem(void) { return @protocol(UIPopoverPresentationControllerSourceItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPreviewActionItem(void) { return @protocol(UIPreviewActionItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPreviewInteractionDelegate(void) { return @protocol(UIPreviewInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPrintInteractionControllerDelegate(void) { return @protocol(UIPrintInteractionControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIPrinterPickerControllerDelegate(void) { return @protocol(UIPrinterPickerControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIResponderStandardEditActions(void) { return @protocol(UIResponderStandardEditActions); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISceneDelegate(void) { return @protocol(UISceneDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIScreenshotServiceDelegate(void) { return @protocol(UIScreenshotServiceDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIScribbleInteractionDelegate(void) { return @protocol(UIScribbleInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIScrollViewAccessibilityDelegate(void) { return @protocol(UIScrollViewAccessibilityDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIScrollViewDelegate(void) { return @protocol(UIScrollViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISearchBarDelegate(void) { return @protocol(UISearchBarDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISearchControllerDelegate(void) { return @protocol(UISearchControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISearchDisplayDelegate(void) { return @protocol(UISearchDisplayDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISearchResultsUpdating(void) { return @protocol(UISearchResultsUpdating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISearchSuggestion(void) { return @protocol(UISearchSuggestion); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISearchTextFieldDelegate(void) { return @protocol(UISearchTextFieldDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISearchTextFieldPasteItem(void) { return @protocol(UISearchTextFieldPasteItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIShapeProvider(void) { return @protocol(UIShapeProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISheetPresentationControllerDelegate(void) { return @protocol(UISheetPresentationControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISheetPresentationControllerDetentResolutionContext(void) { return @protocol(UISheetPresentationControllerDetentResolutionContext); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISplitViewControllerDelegate(void) { return @protocol(UISplitViewControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISpringLoadedInteractionBehavior(void) { return @protocol(UISpringLoadedInteractionBehavior); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISpringLoadedInteractionContext(void) { return @protocol(UISpringLoadedInteractionContext); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISpringLoadedInteractionEffect(void) { return @protocol(UISpringLoadedInteractionEffect); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UISpringLoadedInteractionSupporting(void) { return @protocol(UISpringLoadedInteractionSupporting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIStateRestoring(void) { return @protocol(UIStateRestoring); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITabBarControllerDelegate(void) { return @protocol(UITabBarControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITabBarControllerSidebarAnimating(void) { return @protocol(UITabBarControllerSidebarAnimating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITabBarControllerSidebarDelegate(void) { return @protocol(UITabBarControllerSidebarDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITabBarDelegate(void) { return @protocol(UITabBarDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITableViewDataSource(void) { return @protocol(UITableViewDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITableViewDataSourcePrefetching(void) { return @protocol(UITableViewDataSourcePrefetching); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITableViewDelegate(void) { return @protocol(UITableViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITableViewDragDelegate(void) { return @protocol(UITableViewDragDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITableViewDropCoordinator(void) { return @protocol(UITableViewDropCoordinator); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITableViewDropDelegate(void) { return @protocol(UITableViewDropDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITableViewDropItem(void) { return @protocol(UITableViewDropItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITableViewDropPlaceholderContext(void) { return @protocol(UITableViewDropPlaceholderContext); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextCursorView(void) { return @protocol(UITextCursorView); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextDocumentProxy(void) { return @protocol(UITextDocumentProxy); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextDragDelegate(void) { return @protocol(UITextDragDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextDragRequest(void) { return @protocol(UITextDragRequest); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextDraggable(void) { return @protocol(UITextDraggable); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextDropDelegate(void) { return @protocol(UITextDropDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextDropRequest(void) { return @protocol(UITextDropRequest); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextDroppable(void) { return @protocol(UITextDroppable); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextFieldDelegate(void) { return @protocol(UITextFieldDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextFormattingCoordinatorDelegate(void) { return @protocol(UITextFormattingCoordinatorDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextFormattingViewControllerDelegate(void) { return @protocol(UITextFormattingViewControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextInput(void) { return @protocol(UITextInput); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextInputDelegate(void) { return @protocol(UITextInputDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextInputTokenizer(void) { return @protocol(UITextInputTokenizer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextInputTraits(void) { return @protocol(UITextInputTraits); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextInteractionDelegate(void) { return @protocol(UITextInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextPasteConfigurationSupporting(void) { return @protocol(UITextPasteConfigurationSupporting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextPasteDelegate(void) { return @protocol(UITextPasteDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextPasteItem(void) { return @protocol(UITextPasteItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextSearchAggregator(void) { return @protocol(UITextSearchAggregator); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextSearching(void) { return @protocol(UITextSearching); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextSelectionDisplayInteractionDelegate(void) { return @protocol(UITextSelectionDisplayInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextSelectionHandleView(void) { return @protocol(UITextSelectionHandleView); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextSelectionHighlightView(void) { return @protocol(UITextSelectionHighlightView); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITextViewDelegate(void) { return @protocol(UITextViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITimingCurveProvider(void) { return @protocol(UITimingCurveProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIToolTipInteractionDelegate(void) { return @protocol(UIToolTipInteractionDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIToolbarDelegate(void) { return @protocol(UIToolbarDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITraitChangeObservable(void) { return @protocol(UITraitChangeObservable); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITraitChangeRegistration(void) { return @protocol(UITraitChangeRegistration); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITraitDefinition(void) { return @protocol(UITraitDefinition); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITraitEnvironment(void) { return @protocol(UITraitEnvironment); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UITraitOverrides(void) { return @protocol(UITraitOverrides); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIUserActivityRestoring(void) { return @protocol(UIUserActivityRestoring); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIVideoEditorControllerDelegate(void) { return @protocol(UIVideoEditorControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewAnimating(void) { return @protocol(UIViewAnimating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerAnimatedTransitioning(void) { return @protocol(UIViewControllerAnimatedTransitioning); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerContextTransitioning(void) { return @protocol(UIViewControllerContextTransitioning); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerInteractiveTransitioning(void) { return @protocol(UIViewControllerInteractiveTransitioning); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerPreviewing(void) { return @protocol(UIViewControllerPreviewing); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerPreviewingDelegate(void) { return @protocol(UIViewControllerPreviewingDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerRestoration(void) { return @protocol(UIViewControllerRestoration); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerTransitionCoordinator(void) { return @protocol(UIViewControllerTransitionCoordinator); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerTransitionCoordinatorContext(void) { return @protocol(UIViewControllerTransitionCoordinatorContext); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewControllerTransitioningDelegate(void) { return @protocol(UIViewControllerTransitioningDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIViewImplicitlyAnimating(void) { return @protocol(UIViewImplicitlyAnimating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIWebViewDelegate(void) { return @protocol(UIWebViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIWindowSceneDelegate(void) { return @protocol(UIWindowSceneDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1bc7x65_UIWritingToolsCoordinatorDelegate(void) { return @protocol(UIWritingToolsCoordinatorDelegate); }
#undef BLOCKING_BLOCK_IMPL

#pragma clang diagnostic pop

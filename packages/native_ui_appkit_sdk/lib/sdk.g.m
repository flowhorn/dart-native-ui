#import <Metal/Metal.h>
#include <stdint.h>
#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <AppKit/AppKit.h>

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
Protocol* _1vvdvpi_CAAction(void) { return @protocol(CAAction); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_CALayerDelegate(void) { return @protocol(CALayerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_CALayoutManager(void) { return @protocol(CALayoutManager); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_CAMediaTiming(void) { return @protocol(CAMediaTiming); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_CTAdaptiveImageProviding(void) { return @protocol(CTAdaptiveImageProviding); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_MTLTexture(void) { return @protocol(MTLTexture); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibility(void) { return @protocol(NSAccessibility); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityButton(void) { return @protocol(NSAccessibilityButton); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityCheckBox(void) { return @protocol(NSAccessibilityCheckBox); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityColor(void) { return @protocol(NSAccessibilityColor); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityContainsTransientUI(void) { return @protocol(NSAccessibilityContainsTransientUI); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityCustomRotorItemSearchDelegate(void) { return @protocol(NSAccessibilityCustomRotorItemSearchDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityElement(void) { return @protocol(NSAccessibilityElement); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityElementLoading(void) { return @protocol(NSAccessibilityElementLoading); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityGroup(void) { return @protocol(NSAccessibilityGroup); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityImage(void) { return @protocol(NSAccessibilityImage); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityLayoutArea(void) { return @protocol(NSAccessibilityLayoutArea); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityLayoutItem(void) { return @protocol(NSAccessibilityLayoutItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityList(void) { return @protocol(NSAccessibilityList); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityNavigableStaticText(void) { return @protocol(NSAccessibilityNavigableStaticText); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityOutline(void) { return @protocol(NSAccessibilityOutline); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityProgressIndicator(void) { return @protocol(NSAccessibilityProgressIndicator); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityRadioButton(void) { return @protocol(NSAccessibilityRadioButton); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityRow(void) { return @protocol(NSAccessibilityRow); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilitySlider(void) { return @protocol(NSAccessibilitySlider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityStaticText(void) { return @protocol(NSAccessibilityStaticText); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityStepper(void) { return @protocol(NSAccessibilityStepper); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilitySwitch(void) { return @protocol(NSAccessibilitySwitch); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAccessibilityTable(void) { return @protocol(NSAccessibilityTable); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAlertDelegate(void) { return @protocol(NSAlertDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAlignmentFeedbackToken(void) { return @protocol(NSAlignmentFeedbackToken); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAnimatablePropertyContainer(void) { return @protocol(NSAnimatablePropertyContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAnimationDelegate(void) { return @protocol(NSAnimationDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSAppearanceCustomization(void) { return @protocol(NSAppearanceCustomization); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSApplicationDelegate(void) { return @protocol(NSApplicationDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSBrowserDelegate(void) { return @protocol(NSBrowserDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCandidateListTouchBarItemDelegate(void) { return @protocol(NSCandidateListTouchBarItemDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSChangeSpelling(void) { return @protocol(NSChangeSpelling); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCloudSharingServiceDelegate(void) { return @protocol(NSCloudSharingServiceDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCloudSharingValidation(void) { return @protocol(NSCloudSharingValidation); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionLayoutContainer(void) { return @protocol(NSCollectionLayoutContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionLayoutEnvironment(void) { return @protocol(NSCollectionLayoutEnvironment); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionLayoutVisibleItem(void) { return @protocol(NSCollectionLayoutVisibleItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionViewDataSource(void) { return @protocol(NSCollectionViewDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionViewDelegate(void) { return @protocol(NSCollectionViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionViewDelegateFlowLayout(void) { return @protocol(NSCollectionViewDelegateFlowLayout); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionViewElement(void) { return @protocol(NSCollectionViewElement); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionViewPrefetching(void) { return @protocol(NSCollectionViewPrefetching); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSCollectionViewSectionHeaderView(void) { return @protocol(NSCollectionViewSectionHeaderView); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSColorChanging(void) { return @protocol(NSColorChanging); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSColorPickingCustom(void) { return @protocol(NSColorPickingCustom); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSColorPickingDefault(void) { return @protocol(NSColorPickingDefault); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSComboBoxCellDataSource(void) { return @protocol(NSComboBoxCellDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSComboBoxDataSource(void) { return @protocol(NSComboBoxDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSComboBoxDelegate(void) { return @protocol(NSComboBoxDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSControlTextEditingDelegate(void) { return @protocol(NSControlTextEditingDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSDatePickerCellDelegate(void) { return @protocol(NSDatePickerCellDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSDockTilePlugIn(void) { return @protocol(NSDockTilePlugIn); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSDraggingDestination(void) { return @protocol(NSDraggingDestination); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSDraggingInfo(void) { return @protocol(NSDraggingInfo); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSDraggingSource(void) { return @protocol(NSDraggingSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSDrawerDelegate(void) { return @protocol(NSDrawerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSEditor(void) { return @protocol(NSEditor); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSEditorRegistration(void) { return @protocol(NSEditorRegistration); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSExtensionRequestHandling(void) { return @protocol(NSExtensionRequestHandling); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSFileManagerDelegate(void) { return @protocol(NSFileManagerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSFilePresenter(void) { return @protocol(NSFilePresenter); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSFilePromiseProviderDelegate(void) { return @protocol(NSFilePromiseProviderDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSFontChanging(void) { return @protocol(NSFontChanging); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSGestureRecognizerDelegate(void) { return @protocol(NSGestureRecognizerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSGlyphStorage(void) { return @protocol(NSGlyphStorage); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSHapticFeedbackPerformer(void) { return @protocol(NSHapticFeedbackPerformer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSIgnoreMisspelledWords(void) { return @protocol(NSIgnoreMisspelledWords); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSImageDelegate(void) { return @protocol(NSImageDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSInputServerMouseTracker(void) { return @protocol(NSInputServerMouseTracker); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSInputServiceProvider(void) { return @protocol(NSInputServiceProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSLayoutManagerDelegate(void) { return @protocol(NSLayoutManagerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSLocking(void) { return @protocol(NSLocking); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSMatrixDelegate(void) { return @protocol(NSMatrixDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSMenuDelegate(void) { return @protocol(NSMenuDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSMenuItemValidation(void) { return @protocol(NSMenuItemValidation); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSOpenSavePanelDelegate(void) { return @protocol(NSOpenSavePanelDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSOutlineViewDataSource(void) { return @protocol(NSOutlineViewDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSOutlineViewDelegate(void) { return @protocol(NSOutlineViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPageControllerDelegate(void) { return @protocol(NSPageControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPasteboardItemDataProvider(void) { return @protocol(NSPasteboardItemDataProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPasteboardReading(void) { return @protocol(NSPasteboardReading); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPasteboardTypeOwner(void) { return @protocol(NSPasteboardTypeOwner); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPasteboardWriting(void) { return @protocol(NSPasteboardWriting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPathCellDelegate(void) { return @protocol(NSPathCellDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPathControlDelegate(void) { return @protocol(NSPathControlDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPopoverDelegate(void) { return @protocol(NSPopoverDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPredicateValidating(void) { return @protocol(NSPredicateValidating); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPreviewRepresentableActivityItem(void) { return @protocol(NSPreviewRepresentableActivityItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSPrintPanelAccessorizing(void) { return @protocol(NSPrintPanelAccessorizing); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSProgressReporting(void) { return @protocol(NSProgressReporting); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSRuleEditorDelegate(void) { return @protocol(NSRuleEditorDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSScrubberDataSource(void) { return @protocol(NSScrubberDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSScrubberDelegate(void) { return @protocol(NSScrubberDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSScrubberFlowLayoutDelegate(void) { return @protocol(NSScrubberFlowLayoutDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSearchFieldDelegate(void) { return @protocol(NSSearchFieldDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSeguePerforming(void) { return @protocol(NSSeguePerforming); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSServicesMenuRequestor(void) { return @protocol(NSServicesMenuRequestor); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSharingServiceDelegate(void) { return @protocol(NSSharingServiceDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSharingServicePickerDelegate(void) { return @protocol(NSSharingServicePickerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSharingServicePickerToolbarItemDelegate(void) { return @protocol(NSSharingServicePickerToolbarItemDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSharingServicePickerTouchBarItemDelegate(void) { return @protocol(NSSharingServicePickerTouchBarItemDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSoundDelegate(void) { return @protocol(NSSoundDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSpeechRecognizerDelegate(void) { return @protocol(NSSpeechRecognizerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSpeechSynthesizerDelegate(void) { return @protocol(NSSpeechSynthesizerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSplitViewDelegate(void) { return @protocol(NSSplitViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSSpringLoadingDestination(void) { return @protocol(NSSpringLoadingDestination); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSStackViewDelegate(void) { return @protocol(NSStackViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSStandardKeyBindingResponding(void) { return @protocol(NSStandardKeyBindingResponding); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSStatusItemExpandedInterfaceDelegate(void) { return @protocol(NSStatusItemExpandedInterfaceDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTabViewDelegate(void) { return @protocol(NSTabViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTableViewDataSource(void) { return @protocol(NSTableViewDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTableViewDelegate(void) { return @protocol(NSTableViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextAttachmentCell(void) { return @protocol(NSTextAttachmentCell); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextAttachmentContainer(void) { return @protocol(NSTextAttachmentContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextAttachmentLayout(void) { return @protocol(NSTextAttachmentLayout); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextCheckingClient(void) { return @protocol(NSTextCheckingClient); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextContent(void) { return @protocol(NSTextContent); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextContentManagerDelegate(void) { return @protocol(NSTextContentManagerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextContentStorageDelegate(void) { return @protocol(NSTextContentStorageDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextDelegate(void) { return @protocol(NSTextDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextElementProvider(void) { return @protocol(NSTextElementProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextFieldDelegate(void) { return @protocol(NSTextFieldDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextFinderBarContainer(void) { return @protocol(NSTextFinderBarContainer); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextFinderClient(void) { return @protocol(NSTextFinderClient); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextInput(void) { return @protocol(NSTextInput); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextInputClient(void) { return @protocol(NSTextInputClient); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextInputTraits(void) { return @protocol(NSTextInputTraits); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextLayoutManagerDelegate(void) { return @protocol(NSTextLayoutManagerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextLayoutOrientationProvider(void) { return @protocol(NSTextLayoutOrientationProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextLocation(void) { return @protocol(NSTextLocation); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextSelectionDataSource(void) { return @protocol(NSTextSelectionDataSource); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextSelectionManagerDelegate(void) { return @protocol(NSTextSelectionManagerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextStorageDelegate(void) { return @protocol(NSTextStorageDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextStorageObserving(void) { return @protocol(NSTextStorageObserving); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextViewDelegate(void) { return @protocol(NSTextViewDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextViewportLayoutControllerDelegate(void) { return @protocol(NSTextViewportLayoutControllerDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextViewportRenderingSurface(void) { return @protocol(NSTextViewportRenderingSurface); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTextViewportRenderingSurfaceKey(void) { return @protocol(NSTextViewportRenderingSurfaceKey); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTokenFieldCellDelegate(void) { return @protocol(NSTokenFieldCellDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTokenFieldDelegate(void) { return @protocol(NSTokenFieldDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSToolbarDelegate(void) { return @protocol(NSToolbarDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSToolbarItemValidation(void) { return @protocol(NSToolbarItemValidation); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTouchBarDelegate(void) { return @protocol(NSTouchBarDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSTouchBarProvider(void) { return @protocol(NSTouchBarProvider); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSUserActivityDelegate(void) { return @protocol(NSUserActivityDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSUserActivityRestoring(void) { return @protocol(NSUserActivityRestoring); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSUserInterfaceCompression(void) { return @protocol(NSUserInterfaceCompression); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSUserInterfaceItemIdentification(void) { return @protocol(NSUserInterfaceItemIdentification); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSUserInterfaceItemSearching(void) { return @protocol(NSUserInterfaceItemSearching); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSUserInterfaceValidations(void) { return @protocol(NSUserInterfaceValidations); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSValidatedUserInterfaceItem(void) { return @protocol(NSValidatedUserInterfaceItem); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSViewContentSelectionInfo(void) { return @protocol(NSViewContentSelectionInfo); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSViewControllerPresentationAnimator(void) { return @protocol(NSViewControllerPresentationAnimator); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSViewLayerContentScaleDelegate(void) { return @protocol(NSViewLayerContentScaleDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSViewToolTipOwner(void) { return @protocol(NSViewToolTipOwner); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSWindowDelegate(void) { return @protocol(NSWindowDelegate); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSWindowRestoration(void) { return @protocol(NSWindowRestoration); }

__attribute__((visibility("default"))) __attribute__((used))
Protocol* _1vvdvpi_NSWritingToolsCoordinatorDelegate(void) { return @protocol(NSWritingToolsCoordinatorDelegate); }

typedef double  (^_ProtocolTrampoline)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_5bm8w8(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef double  (^_ProtocolTrampoline_1)(void * sel, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_1fuhj8e(id target, void * sel, id arg1, long arg2, long arg3) {
  return ((_ProtocolTrampoline_1)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef double  (^_ProtocolTrampoline_2)(void * sel, id arg1, long arg2, BOOL arg3, double arg4);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_b7h1rb(id target, void * sel, id arg1, long arg2, BOOL arg3, double arg4) {
  return ((_ProtocolTrampoline_2)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef double  (^_ProtocolTrampoline_3)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_mj5w82(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_3)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef double  (^_ProtocolTrampoline_4)(void * sel, id arg1, unsigned long arg2, struct CGRect arg3);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_1csvj5s(id target, void * sel, id arg1, unsigned long arg2, struct CGRect arg3) {
  return ((_ProtocolTrampoline_4)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef double  (^_ProtocolTrampoline_5)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_1kspct0(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_5)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef double  (^_ProtocolTrampoline_6)(void * sel, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_lwcz9r(id target, void * sel, struct CGPoint arg1) {
  return ((_ProtocolTrampoline_6)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef double  (^_ProtocolTrampoline_7)(void * sel, id arg1, double arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_f2ihi3(id target, void * sel, id arg1, double arg2, long arg3) {
  return ((_ProtocolTrampoline_7)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef double  (^_ProtocolTrampoline_8)(void * sel, unsigned long arg1);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_ae6hkl(id target, void * sel, unsigned long arg1) {
  return ((_ProtocolTrampoline_8)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGImage *  (^_ProtocolTrampoline_9)(void * sel, struct CGSize arg1, double arg2, struct CGPoint * arg3, struct CGSize * arg4);
__attribute__((visibility("default"))) __attribute__((used))
struct CGImage *  _1vvdvpi_protocolTrampoline_1p89e63(id target, void * sel, struct CGSize arg1, double arg2, struct CGPoint * arg3, struct CGSize * arg4) {
  return ((_ProtocolTrampoline_9)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef struct CGPoint  (^_ProtocolTrampoline_10)(void * sel, struct CGPoint arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGPoint  _1vvdvpi_protocolTrampoline_17ipln5(id target, void * sel, struct CGPoint arg1, id arg2) {
  return ((_ProtocolTrampoline_10)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGRect  (^_ProtocolTrampoline_11)(void * sel, id arg1, id arg2, id arg3, struct CGRect arg4, struct CGPoint arg5);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_1ravc6k(id target, void * sel, id arg1, id arg2, id arg3, struct CGRect arg4, struct CGPoint arg5) {
  return ((_ProtocolTrampoline_11)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef struct CGRect  (^_ProtocolTrampoline_12)(void * sel, id arg1, struct CGRect arg2, struct CGPoint arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_iqdvkd(id target, void * sel, id arg1, struct CGRect arg2, struct CGPoint arg3, unsigned long arg4) {
  return ((_ProtocolTrampoline_12)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef struct CGRect  (^_ProtocolTrampoline_13)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_szn7s6(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_13)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGSize  (^_ProtocolTrampoline_14)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1vvdvpi_protocolTrampoline_xmxmuf(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_14)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_15)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_xr62hr(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_15)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_16)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_zi5eed(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_16)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef NSAccessibilityOrientation  (^_ProtocolTrampoline_17)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSAccessibilityOrientation  _1vvdvpi_protocolTrampoline_ua0zt4(id target, void * sel) {
  return ((_ProtocolTrampoline_17)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSAccessibilityRulerMarkerType  (^_ProtocolTrampoline_18)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSAccessibilityRulerMarkerType  _1vvdvpi_protocolTrampoline_1sop3vw(id target, void * sel) {
  return ((_ProtocolTrampoline_18)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSAccessibilitySortDirection  (^_ProtocolTrampoline_19)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSAccessibilitySortDirection  _1vvdvpi_protocolTrampoline_1gh8zj5(id target, void * sel) {
  return ((_ProtocolTrampoline_19)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSAccessibilityUnits  (^_ProtocolTrampoline_20)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSAccessibilityUnits  _1vvdvpi_protocolTrampoline_1600k13(id target, void * sel) {
  return ((_ProtocolTrampoline_20)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_21)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1mbt9g9(id target, void * sel) {
  return ((_ProtocolTrampoline_21)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSApplicationPresentationOptions  (^_ProtocolTrampoline_22)(void * sel, id arg1, NSApplicationPresentationOptions arg2);
__attribute__((visibility("default"))) __attribute__((used))
NSApplicationPresentationOptions  _1vvdvpi_protocolTrampoline_o924zt(id target, void * sel, id arg1, NSApplicationPresentationOptions arg2) {
  return ((_ProtocolTrampoline_22)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef NSApplicationPrintReply  (^_ProtocolTrampoline_23)(void * sel, id arg1, id arg2, id arg3, BOOL arg4);
__attribute__((visibility("default"))) __attribute__((used))
NSApplicationPrintReply  _1vvdvpi_protocolTrampoline_1ntoid(id target, void * sel, id arg1, id arg2, id arg3, BOOL arg4) {
  return ((_ProtocolTrampoline_23)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef NSApplicationTerminateReply  (^_ProtocolTrampoline_24)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSApplicationTerminateReply  _1vvdvpi_protocolTrampoline_dl2wbd(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_24)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_25)(void * sel, id arg1, id arg2, id arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_9e3h5l(id target, void * sel, id arg1, id arg2, id arg3, long arg4) {
  return ((_ProtocolTrampoline_25)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_26)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1yw2rcr(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_26)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_27)(void * sel, id arg1, id arg2, id arg3, struct _NSRange arg4, long * arg5);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1c30j5d(id target, void * sel, id arg1, id arg2, id arg3, struct _NSRange arg4, long * arg5) {
  return ((_ProtocolTrampoline_27)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef id  (^_ProtocolTrampoline_28)(void * sel, struct _NSRange arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_xzy3cf(id target, void * sel, struct _NSRange arg1) {
  return ((_ProtocolTrampoline_28)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_29)(void * sel, id arg1, long arg2, NSTableRowActionEdge arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_9a8fyd(id target, void * sel, id arg1, long arg2, NSTableRowActionEdge arg3) {
  return ((_ProtocolTrampoline_29)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_30)(void * sel, id arg1, id arg2, id arg3, struct _NSRange arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1rp5l9d(id target, void * sel, id arg1, id arg2, id arg3, struct _NSRange arg4) {
  return ((_ProtocolTrampoline_30)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_31)(void * sel, id arg1, id arg2, struct _NSRange arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1sfqckr(id target, void * sel, id arg1, id arg2, struct _NSRange arg3) {
  return ((_ProtocolTrampoline_31)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_32)(void * sel, id arg1, id arg2, struct _NSRange arg3, long * arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1cinhbv(id target, void * sel, id arg1, id arg2, struct _NSRange arg3, long * arg4) {
  return ((_ProtocolTrampoline_32)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_33)(void * sel, id arg1, struct _NSRange arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_ggvik5(id target, void * sel, id arg1, struct _NSRange arg2) {
  return ((_ProtocolTrampoline_33)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_34)(void * sel, id arg1, struct _NSRange arg2, uint64_t arg3, id arg4, id arg5, id arg6, long arg7);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_145pe2u(id target, void * sel, id arg1, struct _NSRange arg2, uint64_t arg3, id arg4, id arg5, id arg6, long arg7) {
  return ((_ProtocolTrampoline_34)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6, arg7);
}

typedef id  (^_ProtocolTrampoline_35)(void * sel, id arg1, id arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1mpupby(id target, void * sel, id arg1, id arg2, unsigned long arg3) {
  return ((_ProtocolTrampoline_35)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_36)(void * sel, id arg1, id arg2, long arg3, long * arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1f6rkc7(id target, void * sel, id arg1, id arg2, long arg3, long * arg4) {
  return ((_ProtocolTrampoline_36)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_37)(void * sel, struct _NSRange arg1, struct _NSRange * arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_17bmapz(id target, void * sel, struct _NSRange arg1, struct _NSRange * arg2) {
  return ((_ProtocolTrampoline_37)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_38)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1tgdqpb(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_38)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef NSCloudKitSharingServiceOptions  (^_ProtocolTrampoline_39)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
NSCloudKitSharingServiceOptions  _1vvdvpi_protocolTrampoline_1syiric(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_39)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef NSCollectionElementCategory  (^_ProtocolTrampoline_40)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSCollectionElementCategory  _1vvdvpi_protocolTrampoline_etyamm(id target, void * sel) {
  return ((_ProtocolTrampoline_40)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSColorPanelMode  (^_ProtocolTrampoline_41)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSColorPanelMode  _1vvdvpi_protocolTrampoline_160f7hy(id target, void * sel) {
  return ((_ProtocolTrampoline_41)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSComparisonResult  (^_ProtocolTrampoline_42)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSComparisonResult  _1vvdvpi_protocolTrampoline_1xws32k(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_42)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef NSControlCharacterAction  (^_ProtocolTrampoline_43)(void * sel, id arg1, NSControlCharacterAction arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
NSControlCharacterAction  _1vvdvpi_protocolTrampoline_505ew6(id target, void * sel, id arg1, NSControlCharacterAction arg2, unsigned long arg3) {
  return ((_ProtocolTrampoline_43)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_44)(void * sel, id arg1, id arg2, BOOL arg3, unsigned long arg4, struct _NSRange * arg5);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_obu6t0(id target, void * sel, id arg1, id arg2, BOOL arg3, unsigned long arg4, struct _NSRange * arg5) {
  return ((_ProtocolTrampoline_44)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef id  (^_ProtocolTrampoline_45)(void * sel, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_qfyidt(id target, void * sel, id arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_45)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_46)(void * sel, id arg1, struct _NSRange arg2, id arg3, uint64_t * arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1wersru(id target, void * sel, id arg1, struct _NSRange arg2, id arg3, uint64_t * arg4) {
  return ((_ProtocolTrampoline_46)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef struct NSDirectionalEdgeInsets  (^_ProtocolTrampoline_47)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct NSDirectionalEdgeInsets  _1vvdvpi_protocolTrampoline_1qyypoa(id target, void * sel) {
  return ((_ProtocolTrampoline_47)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSDragOperation  (^_ProtocolTrampoline_48)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_opoy27(id target, void * sel) {
  return ((_ProtocolTrampoline_48)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSDragOperation  (^_ProtocolTrampoline_49)(void * sel, id arg1, id arg2, long * arg3, long * arg4, NSBrowserDropOperation * arg5);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_1pxm63y(id target, void * sel, id arg1, id arg2, long * arg3, long * arg4, NSBrowserDropOperation * arg5) {
  return ((_ProtocolTrampoline_49)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef NSDragOperation  (^_ProtocolTrampoline_50)(void * sel, id arg1, id arg2, id * arg3, NSCollectionViewDropOperation * arg4);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_ae1ot0(id target, void * sel, id arg1, id arg2, id * arg3, NSCollectionViewDropOperation * arg4) {
  return ((_ProtocolTrampoline_50)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef NSDragOperation  (^_ProtocolTrampoline_51)(void * sel, id arg1, id arg2, long * arg3, NSCollectionViewDropOperation * arg4);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_rkv09v(id target, void * sel, id arg1, id arg2, long * arg3, NSCollectionViewDropOperation * arg4) {
  return ((_ProtocolTrampoline_51)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef NSDragOperation  (^_ProtocolTrampoline_52)(void * sel, id arg1, NSDraggingContext arg2);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_144wi1g(id target, void * sel, id arg1, NSDraggingContext arg2) {
  return ((_ProtocolTrampoline_52)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef NSDragOperation  (^_ProtocolTrampoline_53)(void * sel, id arg1, id arg2, id arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_zajc1v(id target, void * sel, id arg1, id arg2, id arg3, long arg4) {
  return ((_ProtocolTrampoline_53)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef NSDragOperation  (^_ProtocolTrampoline_54)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_ulsrbf(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_54)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef NSDragOperation  (^_ProtocolTrampoline_55)(void * sel, id arg1, id arg2, long arg3, NSTableViewDropOperation arg4);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_1yx9laf(id target, void * sel, id arg1, id arg2, long arg3, NSTableViewDropOperation arg4) {
  return ((_ProtocolTrampoline_55)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef NSDragOperation  (^_ProtocolTrampoline_56)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSDragOperation  _1vvdvpi_protocolTrampoline_u1rw1h(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_56)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef NSDraggingFormation  (^_ProtocolTrampoline_57)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSDraggingFormation  _1vvdvpi_protocolTrampoline_1c2pgii(id target, void * sel) {
  return ((_ProtocolTrampoline_57)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct NSEdgeInsets  (^_ProtocolTrampoline_58)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct NSEdgeInsets  _1vvdvpi_protocolTrampoline_yx4fwe(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_58)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef NSFontPanelModeMask  (^_ProtocolTrampoline_59)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSFontPanelModeMask  _1vvdvpi_protocolTrampoline_wlkc32(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_59)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_60)(void * sel, struct CGRect arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1a7e3u0(id target, void * sel, struct CGRect arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_60)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_61)(void * sel, struct CGRect arg1, id arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_qwb72h(id target, void * sel, struct CGRect arg1, id arg2, unsigned long arg3) {
  return ((_ProtocolTrampoline_61)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_62)(void * sel, id arg1, id arg2, long arg3, id arg4, struct CGPoint * arg5);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1k3721c(id target, void * sel, id arg1, id arg2, long arg3, id arg4, struct CGPoint * arg5) {
  return ((_ProtocolTrampoline_62)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef id  (^_ProtocolTrampoline_63)(void * sel, id arg1, id arg2, id arg3, struct CGPoint * arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_e90bri(id target, void * sel, id arg1, id arg2, id arg3, struct CGPoint * arg4) {
  return ((_ProtocolTrampoline_63)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_64)(void * sel, id arg1, struct CGRect arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1vkcw9o(id target, void * sel, id arg1, struct CGRect arg2) {
  return ((_ProtocolTrampoline_64)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_65)(void * sel, id arg1, id arg2, struct CGRect * arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1mrep1k(id target, void * sel, id arg1, id arg2, struct CGRect * arg3) {
  return ((_ProtocolTrampoline_65)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef long  (^_ProtocolTrampoline_66)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_fai2e9(id target, void * sel) {
  return ((_ProtocolTrampoline_66)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef long  (^_ProtocolTrampoline_67)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_1e5b3dp(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_67)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef long  (^_ProtocolTrampoline_68)(void * sel, id arg1, long arg2, long arg3, long arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_2ufktv(id target, void * sel, id arg1, long arg2, long arg3, long arg4, id arg5) {
  return ((_ProtocolTrampoline_68)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef long  (^_ProtocolTrampoline_69)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_evw03x(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_69)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef long  (^_ProtocolTrampoline_70)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_sqbvvb(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_70)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef long  (^_ProtocolTrampoline_71)(void * sel, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_1p78ubn(id target, void * sel, long arg1) {
  return ((_ProtocolTrampoline_71)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef long  (^_ProtocolTrampoline_72)(void * sel, id arg1, id arg2, NSRuleEditorRowType arg3);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_93cew3(id target, void * sel, id arg1, id arg2, NSRuleEditorRowType arg3) {
  return ((_ProtocolTrampoline_72)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef long  (^_ProtocolTrampoline_73)(void * sel, id arg1, long arg2, long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_1vphh99(id target, void * sel, id arg1, long arg2, long arg3, id arg4) {
  return ((_ProtocolTrampoline_73)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef long  (^_ProtocolTrampoline_74)(void * sel, id arg1, long arg2, struct _NSRange arg3);
__attribute__((visibility("default"))) __attribute__((used))
long  _1vvdvpi_protocolTrampoline_15zjx8z(id target, void * sel, id arg1, long arg2, struct _NSRange arg3) {
  return ((_ProtocolTrampoline_74)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_75)(void * sel, id arg1, id arg2, id arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1ja1ksk(id target, void * sel, id arg1, id arg2, id arg3, unsigned long arg4) {
  return ((_ProtocolTrampoline_75)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef NSPasteboardWritingOptions  (^_ProtocolTrampoline_76)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
NSPasteboardWritingOptions  _1vvdvpi_protocolTrampoline_zs9fen(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_76)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGPoint  (^_ProtocolTrampoline_77)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct CGPoint  _1vvdvpi_protocolTrampoline_7ohnx8(id target, void * sel) {
  return ((_ProtocolTrampoline_77)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct CGPoint  (^_ProtocolTrampoline_78)(void * sel, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGPoint  _1vvdvpi_protocolTrampoline_loskaj(id target, void * sel, struct CGPoint arg1) {
  return ((_ProtocolTrampoline_78)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct _NSRange  (^_ProtocolTrampoline_79)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct _NSRange  _1vvdvpi_protocolTrampoline_1mh5vs9(id target, void * sel) {
  return ((_ProtocolTrampoline_79)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct _NSRange  (^_ProtocolTrampoline_80)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct _NSRange  _1vvdvpi_protocolTrampoline_ci9aun(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_80)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct _NSRange  (^_ProtocolTrampoline_81)(void * sel, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct _NSRange  _1vvdvpi_protocolTrampoline_8h6smj(id target, void * sel, long arg1) {
  return ((_ProtocolTrampoline_81)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct _NSRange  (^_ProtocolTrampoline_82)(void * sel, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct _NSRange  _1vvdvpi_protocolTrampoline_1lg7chq(id target, void * sel, struct CGPoint arg1) {
  return ((_ProtocolTrampoline_82)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct _NSRange  (^_ProtocolTrampoline_83)(void * sel, id arg1, struct _NSRange arg2, struct _NSRange arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct _NSRange  _1vvdvpi_protocolTrampoline_g9lmej(id target, void * sel, id arg1, struct _NSRange arg2, struct _NSRange arg3) {
  return ((_ProtocolTrampoline_83)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef struct CGRect  (^_ProtocolTrampoline_84)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_1c3uc0w(id target, void * sel) {
  return ((_ProtocolTrampoline_84)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct CGRect  (^_ProtocolTrampoline_85)(void * sel, id arg1, unsigned long arg2, id arg3, struct CGRect arg4, struct CGPoint arg5, unsigned long arg6);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_dunsuy(id target, void * sel, id arg1, unsigned long arg2, id arg3, struct CGRect arg4, struct CGPoint arg5, unsigned long arg6) {
  return ((_ProtocolTrampoline_85)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

typedef struct CGRect  (^_ProtocolTrampoline_86)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_bl8dec(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_86)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGRect  (^_ProtocolTrampoline_87)(void * sel, struct _NSRange arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_ox7a80(id target, void * sel, struct _NSRange arg1) {
  return ((_ProtocolTrampoline_87)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGRect  (^_ProtocolTrampoline_88)(void * sel, struct _NSRange arg1, struct _NSRange * arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_1xytnsq(id target, void * sel, struct _NSRange arg1, struct _NSRange * arg2) {
  return ((_ProtocolTrampoline_88)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGRect  (^_ProtocolTrampoline_89)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_1c2y2tk(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_89)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGRect  (^_ProtocolTrampoline_90)(void * sel, id arg1, struct CGRect arg2, struct CGRect arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_4xhn6i(id target, void * sel, id arg1, struct CGRect arg2, struct CGRect arg3, long arg4) {
  return ((_ProtocolTrampoline_90)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef struct CGRect  (^_ProtocolTrampoline_91)(void * sel, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_1v6e2pd(id target, void * sel, id arg1, struct CGPoint arg2) {
  return ((_ProtocolTrampoline_91)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGRect  (^_ProtocolTrampoline_92)(void * sel, id arg1, struct CGRect arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_jnr01b(id target, void * sel, id arg1, struct CGRect arg2) {
  return ((_ProtocolTrampoline_92)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGRect  (^_ProtocolTrampoline_93)(void * sel, id arg1, id arg2, struct CGRect arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct CGRect  _1vvdvpi_protocolTrampoline_1vg0rmd(id target, void * sel, id arg1, id arg2, struct CGRect arg3) {
  return ((_ProtocolTrampoline_93)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_94)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1xvw1tx(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_94)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_95)(void * sel, id arg1, id arg2, NSCollectionViewItemHighlightState arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_wqwmd5(id target, void * sel, id arg1, id arg2, NSCollectionViewItemHighlightState arg3) {
  return ((_ProtocolTrampoline_95)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef struct CGSize  (^_ProtocolTrampoline_96)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1vvdvpi_protocolTrampoline_1j20mp(id target, void * sel) {
  return ((_ProtocolTrampoline_96)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef struct CGSize  (^_ProtocolTrampoline_97)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1vvdvpi_protocolTrampoline_ckubc3(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_97)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef struct CGSize  (^_ProtocolTrampoline_98)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1vvdvpi_protocolTrampoline_141imqv(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_98)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef struct CGSize  (^_ProtocolTrampoline_99)(void * sel, id arg1, struct CGSize arg2);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1vvdvpi_protocolTrampoline_gnbb7x(id target, void * sel, id arg1, struct CGSize arg2) {
  return ((_ProtocolTrampoline_99)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef struct CGSize  (^_ProtocolTrampoline_100)(void * sel, struct CGSize arg1);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1vvdvpi_protocolTrampoline_zeon27(id target, void * sel, struct CGSize arg1) {
  return ((_ProtocolTrampoline_100)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef struct CGSize  (^_ProtocolTrampoline_101)(void * sel, id arg1, struct CGSize arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
struct CGSize  _1vvdvpi_protocolTrampoline_1hqtzbn(id target, void * sel, id arg1, struct CGSize arg2, struct CGSize arg3) {
  return ((_ProtocolTrampoline_101)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef NSSpringLoadingHighlight  (^_ProtocolTrampoline_102)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSSpringLoadingHighlight  _1vvdvpi_protocolTrampoline_d6sil9(id target, void * sel) {
  return ((_ProtocolTrampoline_102)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSSpringLoadingOptions  (^_ProtocolTrampoline_103)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSSpringLoadingOptions  _1vvdvpi_protocolTrampoline_50pxk9(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_103)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_104)(void * sel, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_17vitjj(id target, void * sel, id arg1, long arg2, long arg3) {
  return ((_ProtocolTrampoline_104)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_105)(void * sel, id arg1, id arg2, struct CGRect * arg3, id arg4, id arg5, struct CGPoint arg6);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1t8fkvv(id target, void * sel, id arg1, id arg2, struct CGRect * arg3, id arg4, id arg5, struct CGPoint arg6) {
  return ((_ProtocolTrampoline_105)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

typedef id  (^_ProtocolTrampoline_106)(void * sel, id arg1, id arg2, struct CGRect * arg3, id arg4, long arg5, struct CGPoint arg6);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1ppdj67(id target, void * sel, id arg1, id arg2, struct CGRect * arg3, id arg4, long arg5, struct CGPoint arg6) {
  return ((_ProtocolTrampoline_106)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

typedef id  (^_ProtocolTrampoline_107)(void * sel, unsigned long arg1, struct _NSRange * arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_19qfjta(id target, void * sel, unsigned long arg1, struct _NSRange * arg2, BOOL * arg3) {
  return ((_ProtocolTrampoline_107)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_108)(void * sel, id arg1, long arg2, struct CGPoint arg3, void * arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_vja0y6(id target, void * sel, id arg1, long arg2, struct CGPoint arg3, void * arg4) {
  return ((_ProtocolTrampoline_108)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef id  (^_ProtocolTrampoline_109)(void * sel, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1lm7r4t(id target, void * sel, id arg1, id arg2, BOOL arg3) {
  return ((_ProtocolTrampoline_109)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef NSTextCursorAccessoryPlacement  (^_ProtocolTrampoline_110)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSTextCursorAccessoryPlacement  _1vvdvpi_protocolTrampoline_1q0cf5a(id target, void * sel) {
  return ((_ProtocolTrampoline_110)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSTextInputTraitType  (^_ProtocolTrampoline_111)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSTextInputTraitType  _1vvdvpi_protocolTrampoline_1hvujqv(id target, void * sel) {
  return ((_ProtocolTrampoline_111)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSTextLayoutOrientation  (^_ProtocolTrampoline_112)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSTextLayoutOrientation  _1vvdvpi_protocolTrampoline_1hcgfk1(id target, void * sel) {
  return ((_ProtocolTrampoline_112)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef id  (^_ProtocolTrampoline_113)(void * sel, struct CGPoint arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1cizpv0(id target, void * sel, struct CGPoint arg1, id arg2) {
  return ((_ProtocolTrampoline_113)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_114)(void * sel, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1u4xn97(id target, void * sel, id arg1, BOOL arg2) {
  return ((_ProtocolTrampoline_114)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_115)(void * sel, NSTextSelectionGranularity arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1msw0hl(id target, void * sel, NSTextSelectionGranularity arg1, id arg2) {
  return ((_ProtocolTrampoline_115)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef NSTextSelectionNavigationLayoutOrientation  (^_ProtocolTrampoline_116)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSTextSelectionNavigationLayoutOrientation  _1vvdvpi_protocolTrampoline_1kcz7dl(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_116)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef NSTextSelectionNavigationWritingDirection  (^_ProtocolTrampoline_117)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
NSTextSelectionNavigationWritingDirection  _1vvdvpi_protocolTrampoline_1kewuno(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_117)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef NSTokenStyle  (^_ProtocolTrampoline_118)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
NSTokenStyle  _1vvdvpi_protocolTrampoline_1dyn294(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_118)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef unsigned long  (^_ProtocolTrampoline_119)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
unsigned long  _1vvdvpi_protocolTrampoline_1ckyi24(id target, void * sel) {
  return ((_ProtocolTrampoline_119)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef unsigned long  (^_ProtocolTrampoline_120)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
unsigned long  _1vvdvpi_protocolTrampoline_1xrqj4g(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_120)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef unsigned long  (^_ProtocolTrampoline_121)(void * sel, id arg1, unsigned short * arg2, NSGlyphProperty * arg3, unsigned long * arg4, id arg5, struct _NSRange arg6);
__attribute__((visibility("default"))) __attribute__((used))
unsigned long  _1vvdvpi_protocolTrampoline_1njk2hu(id target, void * sel, id arg1, unsigned short * arg2, NSGlyphProperty * arg3, unsigned long * arg4, id arg5, struct _NSRange arg6) {
  return ((_ProtocolTrampoline_121)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

typedef unsigned long  (^_ProtocolTrampoline_122)(void * sel, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
unsigned long  _1vvdvpi_protocolTrampoline_r5c0tn(id target, void * sel, struct CGPoint arg1) {
  return ((_ProtocolTrampoline_122)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_123)(void * sel, struct _NSRange arg1, struct CGRect * arg2, struct _NSRange * arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_g9rctw(id target, void * sel, struct _NSRange arg1, struct CGRect * arg2, struct _NSRange * arg3) {
  return ((_ProtocolTrampoline_123)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_124)(void * sel, id arg1, struct CGRect * arg2, NSRectEdge * arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_erz08o(id target, void * sel, id arg1, struct CGRect * arg2, NSRectEdge * arg3) {
  return ((_ProtocolTrampoline_124)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_125)(void * sel, unsigned long arg1, struct _NSRange * arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_vt1y0w(id target, void * sel, unsigned long arg1, struct _NSRange * arg2) {
  return ((_ProtocolTrampoline_125)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_126)(void * sel, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1ggpu35(id target, void * sel, BOOL arg1) {
  return ((_ProtocolTrampoline_126)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef id  (^_ProtocolTrampoline_127)(void * sel, id arg1, id arg2, NSSharingContentScope * arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_vys0t7(id target, void * sel, id arg1, id arg2, NSSharingContentScope * arg3) {
  return ((_ProtocolTrampoline_127)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef NSWritingToolsBehavior  (^_ProtocolTrampoline_128)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSWritingToolsBehavior  _1vvdvpi_protocolTrampoline_1lr8nud(id target, void * sel) {
  return ((_ProtocolTrampoline_128)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef NSWritingToolsResultOptions  (^_ProtocolTrampoline_129)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
NSWritingToolsResultOptions  _1vvdvpi_protocolTrampoline_3iswoq(id target, void * sel) {
  return ((_ProtocolTrampoline_129)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef BOOL  (^_ProtocolTrampoline_130)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_e3qsqz(id target, void * sel) {
  return ((_ProtocolTrampoline_130)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef BOOL  (^_ProtocolTrampoline_131)(void * sel, id arg1, double arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_cpb8xo(id target, void * sel, id arg1, double arg2, id arg3) {
  return ((_ProtocolTrampoline_131)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_132)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_3su7tt(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_132)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef BOOL  (^_ProtocolTrampoline_133)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_2n06mv(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_133)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_134)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_rptcvw(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_134)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_135)(void * sel, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_9k4e9l(id target, void * sel, id arg1, BOOL arg2) {
  return ((_ProtocolTrampoline_135)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_136)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_jk8du5(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_136)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_137)(void * sel, id arg1, id arg2, long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_3jk1er(id target, void * sel, id arg1, id arg2, long arg3, id arg4) {
  return ((_ProtocolTrampoline_137)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_138)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_1ae3jer(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_138)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_139)(void * sel, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_oyissh(id target, void * sel, id arg1, long arg2, long arg3) {
  return ((_ProtocolTrampoline_139)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_140)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_zsfo0t(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_140)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_141)(void * sel, id arg1, id arg2, long arg3, long arg4, NSBrowserDropOperation arg5);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_mx94ww(id target, void * sel, id arg1, id arg2, long arg3, long arg4, NSBrowserDropOperation arg5) {
  return ((_ProtocolTrampoline_141)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef BOOL  (^_ProtocolTrampoline_142)(void * sel, id arg1, id arg2, id arg3, NSCollectionViewDropOperation arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_17rgzir(id target, void * sel, id arg1, id arg2, id arg3, NSCollectionViewDropOperation arg4) {
  return ((_ProtocolTrampoline_142)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_143)(void * sel, id arg1, id arg2, long arg3, NSCollectionViewDropOperation arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_15x9ftv(id target, void * sel, id arg1, id arg2, long arg3, NSCollectionViewDropOperation arg4) {
  return ((_ProtocolTrampoline_143)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_144)(void * sel, NSColorPanelMode arg1);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_1o8ee36(id target, void * sel, NSColorPanelMode arg1) {
  return ((_ProtocolTrampoline_144)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef BOOL  (^_ProtocolTrampoline_145)(void * sel, id arg1, id arg2, struct objc_selector * arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_1c6g01w(id target, void * sel, id arg1, id arg2, struct objc_selector * arg3) {
  return ((_ProtocolTrampoline_145)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_146)(void * sel, id * arg1);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_jp3gca(id target, void * sel, id * arg1) {
  return ((_ProtocolTrampoline_146)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef BOOL  (^_ProtocolTrampoline_147)(void * sel, id arg1, struct CGRect arg2, id arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_mdqffl(id target, void * sel, id arg1, struct CGRect arg2, id arg3, unsigned long arg4) {
  return ((_ProtocolTrampoline_147)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_148)(void * sel, id arg1, struct CGRect arg2, id arg3, unsigned long arg4, BOOL arg5);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_7vcxix(id target, void * sel, id arg1, struct CGRect arg2, id arg3, unsigned long arg4, BOOL arg5) {
  return ((_ProtocolTrampoline_148)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef BOOL  (^_ProtocolTrampoline_149)(void * sel, id arg1, struct CGRect arg2, id arg3, BOOL arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_b1wn5c(id target, void * sel, id arg1, struct CGRect arg2, id arg3, BOOL arg4) {
  return ((_ProtocolTrampoline_149)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_150)(void * sel, id arg1, id * arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_joosg4(id target, void * sel, id arg1, id * arg2) {
  return ((_ProtocolTrampoline_150)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_151)(void * sel, id arg1, id arg2, id arg3, id * arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_kag8fk(id target, void * sel, id arg1, id arg2, id arg3, id * arg4) {
  return ((_ProtocolTrampoline_151)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_152)(void * sel, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_1em3l8z(id target, void * sel, id arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_152)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_153)(void * sel, id arg1, struct CGRect * arg2, struct CGRect * arg3, double * arg4, id arg5, struct _NSRange arg6);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_1p38w4s(id target, void * sel, id arg1, struct CGRect * arg2, struct CGRect * arg3, double * arg4, id arg5, struct _NSRange arg6) {
  return ((_ProtocolTrampoline_153)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

typedef BOOL  (^_ProtocolTrampoline_154)(void * sel, id arg1, unsigned long arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_16fgsa(id target, void * sel, id arg1, unsigned long arg2) {
  return ((_ProtocolTrampoline_154)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_155)(void * sel, id arg1, id arg2, id * arg3, struct objc_selector * * arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_11zjqzj(id target, void * sel, id arg1, id arg2, id * arg3, struct objc_selector * * arg4) {
  return ((_ProtocolTrampoline_155)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_156)(void * sel, id arg1, id arg2, long arg3, BOOL arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_1d4j51x(id target, void * sel, id arg1, id arg2, long arg3, BOOL arg4) {
  return ((_ProtocolTrampoline_156)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_157)(void * sel, id arg1, id arg2, id arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_1g7q2jb(id target, void * sel, id arg1, id arg2, id arg3, long arg4) {
  return ((_ProtocolTrampoline_157)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_158)(void * sel, NSPredicateOperatorType arg1, id * arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_f46pvg(id target, void * sel, NSPredicateOperatorType arg1, id * arg2) {
  return ((_ProtocolTrampoline_158)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_159)(void * sel, id arg1, id arg2, long arg3, NSTableViewDropOperation arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_ml7ks3(id target, void * sel, id arg1, id arg2, long arg3, NSTableViewDropOperation arg4) {
  return ((_ProtocolTrampoline_159)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_160)(void * sel, id arg1, id arg2, NSTextContentManagerEnumerationOptions arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_r3hakm(id target, void * sel, id arg1, id arg2, NSTextContentManagerEnumerationOptions arg3) {
  return ((_ProtocolTrampoline_160)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_161)(void * sel, id arg1, id arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_7ene1c(id target, void * sel, id arg1, id arg2, unsigned long arg3) {
  return ((_ProtocolTrampoline_161)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_162)(void * sel, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_t3vpwz(id target, void * sel, id arg1, id arg2, BOOL arg3) {
  return ((_ProtocolTrampoline_162)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_163)(void * sel, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_g0ff12(id target, void * sel, id arg1, struct CGPoint arg2) {
  return ((_ProtocolTrampoline_163)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_164)(void * sel, id arg1, struct _NSRange arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_u18wpp(id target, void * sel, id arg1, struct _NSRange arg2, id arg3) {
  return ((_ProtocolTrampoline_164)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_165)(void * sel, id arg1, id arg2, unsigned long arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_1i5xgg4(id target, void * sel, id arg1, id arg2, unsigned long arg3, id arg4, id arg5) {
  return ((_ProtocolTrampoline_165)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

typedef BOOL  (^_ProtocolTrampoline_166)(void * sel, id arg1, struct objc_selector * arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_122cere(id target, void * sel, id arg1, struct objc_selector * arg2) {
  return ((_ProtocolTrampoline_166)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_167)(void * sel, unsigned long arg1);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_15ssoz8(id target, void * sel, unsigned long arg1) {
  return ((_ProtocolTrampoline_167)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef BOOL  (^_ProtocolTrampoline_168)(void * sel, unsigned long arg1, struct CGPoint arg2, unsigned long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_il9yo2(id target, void * sel, unsigned long arg1, struct CGPoint arg2, unsigned long arg3, id arg4) {
  return ((_ProtocolTrampoline_168)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_169)(void * sel, id arg1, id arg2, struct CGPoint arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_6f73nq(id target, void * sel, id arg1, id arg2, struct CGPoint arg3, id arg4) {
  return ((_ProtocolTrampoline_169)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef BOOL  (^_ProtocolTrampoline_170)(void * sel, id arg1, struct CGRect arg2);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_yubn6m(id target, void * sel, id arg1, struct CGRect arg2) {
  return ((_ProtocolTrampoline_170)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef BOOL  (^_ProtocolTrampoline_171)(void * sel, id arg1, id arg2, id * arg3);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_oqebfq(id target, void * sel, id arg1, id arg2, id * arg3) {
  return ((_ProtocolTrampoline_171)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef BOOL  (^_ProtocolTrampoline_172)(void * sel, struct objc_selector * arg1);
__attribute__((visibility("default"))) __attribute__((used))
BOOL  _1vvdvpi_protocolTrampoline_w1e3k0(id target, void * sel, struct objc_selector * arg1) {
  return ((_ProtocolTrampoline_172)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

typedef double  (^_ProtocolTrampoline_173)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
double  _1vvdvpi_protocolTrampoline_tfvuzk(id target, void * sel) {
  return ((_ProtocolTrampoline_173)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef float  (^_ProtocolTrampoline_174)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
float  _1vvdvpi_protocolTrampoline_66c10j(id target, void * sel) {
  return ((_ProtocolTrampoline_174)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

typedef float  (^_ProtocolTrampoline_175)(void * sel, id arg1, float arg2);
__attribute__((visibility("default"))) __attribute__((used))
float  _1vvdvpi_protocolTrampoline_u45tch(id target, void * sel, id arg1, float arg2) {
  return ((_ProtocolTrampoline_175)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1pl9qdv : NSObject
@property (copy) id block;

@end
@implementation _1vvdvpi_BlockArgs_1pl9qdv
@end

typedef void  (^_ListenerTrampoline)(void);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline _1vvdvpi_wrapListenerBlock_1pl9qdv(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline weakSelfBlock = nil;
  _ListenerTrampoline strongSelfBlock = [^void() {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1pl9qdv* args = [[_1vvdvpi_BlockArgs_1pl9qdv alloc] init];
      args.block = weakSelfBlock;

      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline)(void * waiter);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline _1vvdvpi_wrapBlockingBlock_1pl9qdv(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline, ^void(), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1pl9qdv* args = [[_1vvdvpi_BlockArgs_1pl9qdv alloc] init];
      args.block = weakSelfBlock;

      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1pl9qdv* args = [[_1vvdvpi_BlockArgs_1pl9qdv alloc] init];
      args.block = weakSelfBlock;

      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_d66md0 : NSObject
@property (copy) id block;
@property double arg0;
@property NSEventPhase arg1;
@property BOOL arg2;
@property BOOL * arg3;
@end
@implementation _1vvdvpi_BlockArgs_d66md0
@end

typedef void  (^_ListenerTrampoline_1)(double arg0, NSEventPhase arg1, BOOL arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_1 _1vvdvpi_wrapListenerBlock_d66md0(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_1 weakSelfBlock = nil;
  _ListenerTrampoline_1 strongSelfBlock = [^void(double arg0, NSEventPhase arg1, BOOL arg2, BOOL * arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_d66md0* args = [[_1vvdvpi_BlockArgs_d66md0 alloc] init];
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

typedef void  (^_BlockingTrampoline_1)(void * waiter, double arg0, NSEventPhase arg1, BOOL arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_1 _1vvdvpi_wrapBlockingBlock_d66md0(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_1, ^void(double arg0, NSEventPhase arg1, BOOL arg2, BOOL * arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_d66md0* args = [[_1vvdvpi_BlockArgs_d66md0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_d66md0* args = [[_1vvdvpi_BlockArgs_d66md0 alloc] init];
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
@interface _1vvdvpi_BlockArgs_o4flre : NSObject
@property (copy) id block;
@property double arg0;
@property (strong) id arg1;
@property BOOL arg2;
@property BOOL * arg3;
@end
@implementation _1vvdvpi_BlockArgs_o4flre
@end

typedef void  (^_ListenerTrampoline_2)(double arg0, id arg1, BOOL arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_2 _1vvdvpi_wrapListenerBlock_o4flre(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_2 weakSelfBlock = nil;
  _ListenerTrampoline_2 strongSelfBlock = [^void(double arg0, id arg1, BOOL arg2, BOOL * arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_o4flre* args = [[_1vvdvpi_BlockArgs_o4flre alloc] init];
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
_ListenerTrampoline_2 _1vvdvpi_wrapBlockingBlock_o4flre(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_2, ^void(double arg0, id arg1, BOOL arg2, BOOL * arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_o4flre* args = [[_1vvdvpi_BlockArgs_o4flre alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_o4flre* args = [[_1vvdvpi_BlockArgs_o4flre alloc] init];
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
@interface _1vvdvpi_BlockArgs_xtuoz7 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@end
@implementation _1vvdvpi_BlockArgs_xtuoz7
@end

typedef void  (^_ListenerTrampoline_3)(id arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_3 _1vvdvpi_wrapListenerBlock_xtuoz7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_3 weakSelfBlock = nil;
  _ListenerTrampoline_3 strongSelfBlock = [^void(id arg0) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_xtuoz7* args = [[_1vvdvpi_BlockArgs_xtuoz7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_3)(void * waiter, id arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_3 _1vvdvpi_wrapBlockingBlock_xtuoz7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_3, ^void(id arg0), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_xtuoz7* args = [[_1vvdvpi_BlockArgs_xtuoz7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_xtuoz7* args = [[_1vvdvpi_BlockArgs_xtuoz7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_pfv6jd : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (strong) id arg1;
@end
@implementation _1vvdvpi_BlockArgs_pfv6jd
@end

typedef void  (^_ListenerTrampoline_4)(id arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_4 _1vvdvpi_wrapListenerBlock_pfv6jd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_4 weakSelfBlock = nil;
  _ListenerTrampoline_4 strongSelfBlock = [^void(id arg0, id arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_pfv6jd* args = [[_1vvdvpi_BlockArgs_pfv6jd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_4)(void * waiter, id arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_4 _1vvdvpi_wrapBlockingBlock_pfv6jd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_4, ^void(id arg0, id arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_pfv6jd* args = [[_1vvdvpi_BlockArgs_pfv6jd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_pfv6jd* args = [[_1vvdvpi_BlockArgs_pfv6jd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_14v8ia : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property struct CGPoint arg1;
@property (strong) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_14v8ia
@end

typedef void  (^_ListenerTrampoline_5)(id arg0, struct CGPoint arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_5 _1vvdvpi_wrapListenerBlock_14v8ia(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_5 weakSelfBlock = nil;
  _ListenerTrampoline_5 strongSelfBlock = [^void(id arg0, struct CGPoint arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_14v8ia* args = [[_1vvdvpi_BlockArgs_14v8ia alloc] init];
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

typedef void  (^_BlockingTrampoline_5)(void * waiter, id arg0, struct CGPoint arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_5 _1vvdvpi_wrapBlockingBlock_14v8ia(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_5, ^void(id arg0, struct CGPoint arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_14v8ia* args = [[_1vvdvpi_BlockArgs_14v8ia alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_14v8ia* args = [[_1vvdvpi_BlockArgs_14v8ia alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1uqbrux : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property BOOL arg1;
@property BOOL * arg2;
@end
@implementation _1vvdvpi_BlockArgs_1uqbrux
@end

typedef void  (^_ListenerTrampoline_6)(id arg0, BOOL arg1, BOOL * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_6 _1vvdvpi_wrapListenerBlock_1uqbrux(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_6 weakSelfBlock = nil;
  _ListenerTrampoline_6 strongSelfBlock = [^void(id arg0, BOOL arg1, BOOL * arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1uqbrux* args = [[_1vvdvpi_BlockArgs_1uqbrux alloc] init];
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

typedef void  (^_BlockingTrampoline_6)(void * waiter, id arg0, BOOL arg1, BOOL * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_6 _1vvdvpi_wrapBlockingBlock_1uqbrux(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_6, ^void(id arg0, BOOL arg1, BOOL * arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1uqbrux* args = [[_1vvdvpi_BlockArgs_1uqbrux alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1uqbrux* args = [[_1vvdvpi_BlockArgs_1uqbrux alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_rnu2c5 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property BOOL arg1;
@property (strong) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_rnu2c5
@end

typedef void  (^_ListenerTrampoline_7)(id arg0, BOOL arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_7 _1vvdvpi_wrapListenerBlock_rnu2c5(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_7 weakSelfBlock = nil;
  _ListenerTrampoline_7 strongSelfBlock = [^void(id arg0, BOOL arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_rnu2c5* args = [[_1vvdvpi_BlockArgs_rnu2c5 alloc] init];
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

typedef void  (^_BlockingTrampoline_7)(void * waiter, id arg0, BOOL arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_7 _1vvdvpi_wrapBlockingBlock_rnu2c5(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_7, ^void(id arg0, BOOL arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_rnu2c5* args = [[_1vvdvpi_BlockArgs_rnu2c5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_rnu2c5* args = [[_1vvdvpi_BlockArgs_rnu2c5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_15kw6nv : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property long arg1;
@property BOOL * arg2;
@end
@implementation _1vvdvpi_BlockArgs_15kw6nv
@end

typedef void  (^_ListenerTrampoline_8)(id arg0, long arg1, BOOL * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_8 _1vvdvpi_wrapListenerBlock_15kw6nv(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_8 weakSelfBlock = nil;
  _ListenerTrampoline_8 strongSelfBlock = [^void(id arg0, long arg1, BOOL * arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_15kw6nv* args = [[_1vvdvpi_BlockArgs_15kw6nv alloc] init];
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

typedef void  (^_BlockingTrampoline_8)(void * waiter, id arg0, long arg1, BOOL * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_8 _1vvdvpi_wrapBlockingBlock_15kw6nv(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_8, ^void(id arg0, long arg1, BOOL * arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_15kw6nv* args = [[_1vvdvpi_BlockArgs_15kw6nv alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_15kw6nv* args = [[_1vvdvpi_BlockArgs_15kw6nv alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_t8l8el : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property BOOL * arg1;
@end
@implementation _1vvdvpi_BlockArgs_t8l8el
@end

typedef void  (^_ListenerTrampoline_9)(id arg0, BOOL * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_9 _1vvdvpi_wrapListenerBlock_t8l8el(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_9 weakSelfBlock = nil;
  _ListenerTrampoline_9 strongSelfBlock = [^void(id arg0, BOOL * arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_t8l8el* args = [[_1vvdvpi_BlockArgs_t8l8el alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_9)(void * waiter, id arg0, BOOL * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_9 _1vvdvpi_wrapBlockingBlock_t8l8el(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_9, ^void(id arg0, BOOL * arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_t8l8el* args = [[_1vvdvpi_BlockArgs_t8l8el alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_t8l8el* args = [[_1vvdvpi_BlockArgs_t8l8el alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_r8gdi7 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_r8gdi7
@end

typedef void  (^_ListenerTrampoline_10)(id arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_10 _1vvdvpi_wrapListenerBlock_r8gdi7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_10 weakSelfBlock = nil;
  _ListenerTrampoline_10 strongSelfBlock = [^void(id arg0, id arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_r8gdi7* args = [[_1vvdvpi_BlockArgs_r8gdi7 alloc] init];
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

typedef void  (^_BlockingTrampoline_10)(void * waiter, id arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_10 _1vvdvpi_wrapBlockingBlock_r8gdi7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_10, ^void(id arg0, id arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_r8gdi7* args = [[_1vvdvpi_BlockArgs_r8gdi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_r8gdi7* args = [[_1vvdvpi_BlockArgs_r8gdi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1kva9v1 : NSObject
@property (copy) id block;
@property long arg0;
@property (strong) id arg1;
@end
@implementation _1vvdvpi_BlockArgs_1kva9v1
@end

typedef void  (^_ListenerTrampoline_11)(long arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_11 _1vvdvpi_wrapListenerBlock_1kva9v1(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_11 weakSelfBlock = nil;
  _ListenerTrampoline_11 strongSelfBlock = [^void(long arg0, id arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1kva9v1* args = [[_1vvdvpi_BlockArgs_1kva9v1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_11)(void * waiter, long arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_11 _1vvdvpi_wrapBlockingBlock_1kva9v1(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_11, ^void(long arg0, id arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1kva9v1* args = [[_1vvdvpi_BlockArgs_1kva9v1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1kva9v1* args = [[_1vvdvpi_BlockArgs_1kva9v1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1u5zzch : NSObject
@property (copy) id block;
@property long arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property long arg3;
@end
@implementation _1vvdvpi_BlockArgs_1u5zzch
@end

typedef void  (^_ListenerTrampoline_12)(long arg0, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_12 _1vvdvpi_wrapListenerBlock_1u5zzch(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_12 weakSelfBlock = nil;
  _ListenerTrampoline_12 strongSelfBlock = [^void(long arg0, id arg1, id arg2, long arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1u5zzch* args = [[_1vvdvpi_BlockArgs_1u5zzch alloc] init];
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

typedef void  (^_BlockingTrampoline_12)(void * waiter, long arg0, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_12 _1vvdvpi_wrapBlockingBlock_1u5zzch(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_12, ^void(long arg0, id arg1, id arg2, long arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1u5zzch* args = [[_1vvdvpi_BlockArgs_1u5zzch alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1u5zzch* args = [[_1vvdvpi_BlockArgs_1u5zzch alloc] init];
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
@interface _1vvdvpi_BlockArgs_g2d4k : NSObject
@property (copy) id block;
@property NSPageLayoutResult arg0;
@end
@implementation _1vvdvpi_BlockArgs_g2d4k
@end

typedef void  (^_ListenerTrampoline_13)(NSPageLayoutResult arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_13 _1vvdvpi_wrapListenerBlock_g2d4k(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_13 weakSelfBlock = nil;
  _ListenerTrampoline_13 strongSelfBlock = [^void(NSPageLayoutResult arg0) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_g2d4k* args = [[_1vvdvpi_BlockArgs_g2d4k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_13)(void * waiter, NSPageLayoutResult arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_13 _1vvdvpi_wrapBlockingBlock_g2d4k(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_13, ^void(NSPageLayoutResult arg0), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_g2d4k* args = [[_1vvdvpi_BlockArgs_g2d4k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_g2d4k* args = [[_1vvdvpi_BlockArgs_g2d4k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_11ginym : NSObject
@property (copy) id block;
@property NSPrintPanelResult arg0;
@end
@implementation _1vvdvpi_BlockArgs_11ginym
@end

typedef void  (^_ListenerTrampoline_14)(NSPrintPanelResult arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_14 _1vvdvpi_wrapListenerBlock_11ginym(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_14 weakSelfBlock = nil;
  _ListenerTrampoline_14 strongSelfBlock = [^void(NSPrintPanelResult arg0) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_11ginym* args = [[_1vvdvpi_BlockArgs_11ginym alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_14)(void * waiter, NSPrintPanelResult arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_14 _1vvdvpi_wrapBlockingBlock_11ginym(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_14, ^void(NSPrintPanelResult arg0), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_11ginym* args = [[_1vvdvpi_BlockArgs_11ginym alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_11ginym* args = [[_1vvdvpi_BlockArgs_11ginym alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1tv4uax : NSObject
@property (copy) id block;
@property struct _NSRange arg0;
@property (strong) id arg1;
@end
@implementation _1vvdvpi_BlockArgs_1tv4uax
@end

typedef void  (^_ListenerTrampoline_15)(struct _NSRange arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_15 _1vvdvpi_wrapListenerBlock_1tv4uax(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_15 weakSelfBlock = nil;
  _ListenerTrampoline_15 strongSelfBlock = [^void(struct _NSRange arg0, id arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1tv4uax* args = [[_1vvdvpi_BlockArgs_1tv4uax alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_15)(void * waiter, struct _NSRange arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_15 _1vvdvpi_wrapBlockingBlock_1tv4uax(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_15, ^void(struct _NSRange arg0, id arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1tv4uax* args = [[_1vvdvpi_BlockArgs_1tv4uax alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1tv4uax* args = [[_1vvdvpi_BlockArgs_1tv4uax alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1k4qrah : NSObject
@property (copy) id block;
@property struct CGRect arg0;
@property struct CGRect arg1;
@property (strong) id arg2;
@property struct _NSRange arg3;
@property BOOL * arg4;
@end
@implementation _1vvdvpi_BlockArgs_1k4qrah
@end

typedef void  (^_ListenerTrampoline_16)(struct CGRect arg0, struct CGRect arg1, id arg2, struct _NSRange arg3, BOOL * arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_16 _1vvdvpi_wrapListenerBlock_1k4qrah(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_16 weakSelfBlock = nil;
  _ListenerTrampoline_16 strongSelfBlock = [^void(struct CGRect arg0, struct CGRect arg1, id arg2, struct _NSRange arg3, BOOL * arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1k4qrah* args = [[_1vvdvpi_BlockArgs_1k4qrah alloc] init];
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

typedef void  (^_BlockingTrampoline_16)(void * waiter, struct CGRect arg0, struct CGRect arg1, id arg2, struct _NSRange arg3, BOOL * arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_16 _1vvdvpi_wrapBlockingBlock_1k4qrah(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_16, ^void(struct CGRect arg0, struct CGRect arg1, id arg2, struct _NSRange arg3, BOOL * arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1k4qrah* args = [[_1vvdvpi_BlockArgs_1k4qrah alloc] init];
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
      _1vvdvpi_BlockArgs_1k4qrah* args = [[_1vvdvpi_BlockArgs_1k4qrah alloc] init];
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
@interface _1vvdvpi_BlockArgs_aoc6k0 : NSObject
@property (copy) id block;
@property struct CGRect arg0;
@property BOOL * arg1;
@end
@implementation _1vvdvpi_BlockArgs_aoc6k0
@end

typedef void  (^_ListenerTrampoline_17)(struct CGRect arg0, BOOL * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_17 _1vvdvpi_wrapListenerBlock_aoc6k0(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_17 weakSelfBlock = nil;
  _ListenerTrampoline_17 strongSelfBlock = [^void(struct CGRect arg0, BOOL * arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_aoc6k0* args = [[_1vvdvpi_BlockArgs_aoc6k0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_17)(void * waiter, struct CGRect arg0, BOOL * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_17 _1vvdvpi_wrapBlockingBlock_aoc6k0(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_17, ^void(struct CGRect arg0, BOOL * arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_aoc6k0* args = [[_1vvdvpi_BlockArgs_aoc6k0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_aoc6k0* args = [[_1vvdvpi_BlockArgs_aoc6k0 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_3juc99 : NSObject
@property (copy) id block;
@property struct CGRect arg0;
@property double arg1;
@end
@implementation _1vvdvpi_BlockArgs_3juc99
@end

typedef void  (^_ListenerTrampoline_18)(struct CGRect arg0, double arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_18 _1vvdvpi_wrapListenerBlock_3juc99(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_18 weakSelfBlock = nil;
  _ListenerTrampoline_18 strongSelfBlock = [^void(struct CGRect arg0, double arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_3juc99* args = [[_1vvdvpi_BlockArgs_3juc99 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_18)(void * waiter, struct CGRect arg0, double arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_18 _1vvdvpi_wrapBlockingBlock_3juc99(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_18, ^void(struct CGRect arg0, double arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_3juc99* args = [[_1vvdvpi_BlockArgs_3juc99 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_3juc99* args = [[_1vvdvpi_BlockArgs_3juc99 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_fo7rrt : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property BOOL * arg3;
@end
@implementation _1vvdvpi_BlockArgs_fo7rrt
@end

typedef void  (^_ListenerTrampoline_19)(id arg0, id arg1, id arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_19 _1vvdvpi_wrapListenerBlock_fo7rrt(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_19 weakSelfBlock = nil;
  _ListenerTrampoline_19 strongSelfBlock = [^void(id arg0, id arg1, id arg2, BOOL * arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_fo7rrt* args = [[_1vvdvpi_BlockArgs_fo7rrt alloc] init];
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

typedef void  (^_BlockingTrampoline_19)(void * waiter, id arg0, id arg1, id arg2, BOOL * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_19 _1vvdvpi_wrapBlockingBlock_fo7rrt(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_19, ^void(id arg0, id arg1, id arg2, BOOL * arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_fo7rrt* args = [[_1vvdvpi_BlockArgs_fo7rrt alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_fo7rrt* args = [[_1vvdvpi_BlockArgs_fo7rrt alloc] init];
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
@interface _1vvdvpi_BlockArgs_1nvl641 : NSObject
@property (copy) id block;
@property (strong) id arg0;
@property long arg1;
@end
@implementation _1vvdvpi_BlockArgs_1nvl641
@end

typedef void  (^_ListenerTrampoline_20)(id arg0, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_20 _1vvdvpi_wrapListenerBlock_1nvl641(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_20 weakSelfBlock = nil;
  _ListenerTrampoline_20 strongSelfBlock = [^void(id arg0, long arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1nvl641* args = [[_1vvdvpi_BlockArgs_1nvl641 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_20)(void * waiter, id arg0, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_20 _1vvdvpi_wrapBlockingBlock_1nvl641(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_20, ^void(id arg0, long arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1nvl641* args = [[_1vvdvpi_BlockArgs_1nvl641 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1nvl641* args = [[_1vvdvpi_BlockArgs_1nvl641 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1s56lr9 : NSObject
@property (copy) id block;
@property BOOL arg0;
@end
@implementation _1vvdvpi_BlockArgs_1s56lr9
@end

typedef void  (^_ListenerTrampoline_21)(BOOL arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_21 _1vvdvpi_wrapListenerBlock_1s56lr9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_21 weakSelfBlock = nil;
  _ListenerTrampoline_21 strongSelfBlock = [^void(BOOL arg0) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1s56lr9* args = [[_1vvdvpi_BlockArgs_1s56lr9 alloc] init];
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
_ListenerTrampoline_21 _1vvdvpi_wrapBlockingBlock_1s56lr9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_21, ^void(BOOL arg0), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1s56lr9* args = [[_1vvdvpi_BlockArgs_1s56lr9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1s56lr9* args = [[_1vvdvpi_BlockArgs_1s56lr9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_v5hmet : NSObject
@property (copy) id block;
@property float arg0;
@end
@implementation _1vvdvpi_BlockArgs_v5hmet
@end

typedef void  (^_ListenerTrampoline_22)(float arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_22 _1vvdvpi_wrapListenerBlock_v5hmet(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_22 weakSelfBlock = nil;
  _ListenerTrampoline_22 strongSelfBlock = [^void(float arg0) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_v5hmet* args = [[_1vvdvpi_BlockArgs_v5hmet alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_22)(void * waiter, float arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_22 _1vvdvpi_wrapBlockingBlock_v5hmet(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_22, ^void(float arg0), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_v5hmet* args = [[_1vvdvpi_BlockArgs_v5hmet alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_v5hmet* args = [[_1vvdvpi_BlockArgs_v5hmet alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_4sp4xj : NSObject
@property (copy) id block;
@property long arg0;
@end
@implementation _1vvdvpi_BlockArgs_4sp4xj
@end

typedef void  (^_ListenerTrampoline_23)(long arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_23 _1vvdvpi_wrapListenerBlock_4sp4xj(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_23 weakSelfBlock = nil;
  _ListenerTrampoline_23 strongSelfBlock = [^void(long arg0) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_4sp4xj* args = [[_1vvdvpi_BlockArgs_4sp4xj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_23)(void * waiter, long arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_23 _1vvdvpi_wrapBlockingBlock_4sp4xj(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_23, ^void(long arg0), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_4sp4xj* args = [[_1vvdvpi_BlockArgs_4sp4xj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_4sp4xj* args = [[_1vvdvpi_BlockArgs_4sp4xj alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_ovsamd : NSObject
@property (copy) id block;
@property void * arg0;
@end
@implementation _1vvdvpi_BlockArgs_ovsamd
@end

typedef void  (^_ListenerTrampoline_24)(void * arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_24 _1vvdvpi_wrapListenerBlock_ovsamd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_24 weakSelfBlock = nil;
  _ListenerTrampoline_24 strongSelfBlock = [^void(void * arg0) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ovsamd* args = [[_1vvdvpi_BlockArgs_ovsamd alloc] init];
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
_ListenerTrampoline_24 _1vvdvpi_wrapBlockingBlock_ovsamd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_24, ^void(void * arg0), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ovsamd* args = [[_1vvdvpi_BlockArgs_ovsamd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ovsamd* args = [[_1vvdvpi_BlockArgs_ovsamd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_176)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_ovsamd(id target, void * sel) {
  return ((_ProtocolTrampoline_176)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_f167m6 : NSObject
@property (copy) id block;
@property (copy) id arg0;
@end
@implementation _1vvdvpi_BlockArgs_f167m6
@end

typedef void  (^_ListenerTrampoline_25)(id arg0);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_25 _1vvdvpi_wrapListenerBlock_f167m6(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_25 weakSelfBlock = nil;
  _ListenerTrampoline_25 strongSelfBlock = [^void(id arg0) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_f167m6* args = [[_1vvdvpi_BlockArgs_f167m6 alloc] init];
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
_ListenerTrampoline_25 _1vvdvpi_wrapBlockingBlock_f167m6(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_25, ^void(id arg0), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_f167m6* args = [[_1vvdvpi_BlockArgs_f167m6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_f167m6* args = [[_1vvdvpi_BlockArgs_f167m6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_18v1jvf : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@end
@implementation _1vvdvpi_BlockArgs_18v1jvf
@end

typedef void  (^_ListenerTrampoline_26)(void * arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_26 _1vvdvpi_wrapListenerBlock_18v1jvf(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_26 weakSelfBlock = nil;
  _ListenerTrampoline_26 strongSelfBlock = [^void(void * arg0, id arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18v1jvf* args = [[_1vvdvpi_BlockArgs_18v1jvf alloc] init];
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
_ListenerTrampoline_26 _1vvdvpi_wrapBlockingBlock_18v1jvf(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_26, ^void(void * arg0, id arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18v1jvf* args = [[_1vvdvpi_BlockArgs_18v1jvf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18v1jvf* args = [[_1vvdvpi_BlockArgs_18v1jvf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_177)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_18v1jvf(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_177)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_qvcerx : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGContext * arg2;
@end
@implementation _1vvdvpi_BlockArgs_qvcerx
@end

typedef void  (^_ListenerTrampoline_27)(void * arg0, id arg1, struct CGContext * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_27 _1vvdvpi_wrapListenerBlock_qvcerx(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_27 weakSelfBlock = nil;
  _ListenerTrampoline_27 strongSelfBlock = [^void(void * arg0, id arg1, struct CGContext * arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_qvcerx* args = [[_1vvdvpi_BlockArgs_qvcerx alloc] init];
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

typedef void  (^_BlockingTrampoline_27)(void * waiter, void * arg0, id arg1, struct CGContext * arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_27 _1vvdvpi_wrapBlockingBlock_qvcerx(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_27, ^void(void * arg0, id arg1, struct CGContext * arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_qvcerx* args = [[_1vvdvpi_BlockArgs_qvcerx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_qvcerx* args = [[_1vvdvpi_BlockArgs_qvcerx alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_178)(void * sel, id arg1, struct CGContext * arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_qvcerx(id target, void * sel, id arg1, struct CGContext * arg2) {
  return ((_ProtocolTrampoline_178)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_6qimxm : NSObject
@property (copy) id block;
@property void * arg0;
@property NSAccessibilityOrientation arg1;
@end
@implementation _1vvdvpi_BlockArgs_6qimxm
@end

typedef void  (^_ListenerTrampoline_28)(void * arg0, NSAccessibilityOrientation arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_28 _1vvdvpi_wrapListenerBlock_6qimxm(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_28 weakSelfBlock = nil;
  _ListenerTrampoline_28 strongSelfBlock = [^void(void * arg0, NSAccessibilityOrientation arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_6qimxm* args = [[_1vvdvpi_BlockArgs_6qimxm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_28)(void * waiter, void * arg0, NSAccessibilityOrientation arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_28 _1vvdvpi_wrapBlockingBlock_6qimxm(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_28, ^void(void * arg0, NSAccessibilityOrientation arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_6qimxm* args = [[_1vvdvpi_BlockArgs_6qimxm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_6qimxm* args = [[_1vvdvpi_BlockArgs_6qimxm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_179)(void * sel, NSAccessibilityOrientation arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_6qimxm(id target, void * sel, NSAccessibilityOrientation arg1) {
  return ((_ProtocolTrampoline_179)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_w4u4pi : NSObject
@property (copy) id block;
@property void * arg0;
@property NSAccessibilityRulerMarkerType arg1;
@end
@implementation _1vvdvpi_BlockArgs_w4u4pi
@end

typedef void  (^_ListenerTrampoline_29)(void * arg0, NSAccessibilityRulerMarkerType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_29 _1vvdvpi_wrapListenerBlock_w4u4pi(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_29 weakSelfBlock = nil;
  _ListenerTrampoline_29 strongSelfBlock = [^void(void * arg0, NSAccessibilityRulerMarkerType arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_w4u4pi* args = [[_1vvdvpi_BlockArgs_w4u4pi alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_29)(void * waiter, void * arg0, NSAccessibilityRulerMarkerType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_29 _1vvdvpi_wrapBlockingBlock_w4u4pi(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_29, ^void(void * arg0, NSAccessibilityRulerMarkerType arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_w4u4pi* args = [[_1vvdvpi_BlockArgs_w4u4pi alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_w4u4pi* args = [[_1vvdvpi_BlockArgs_w4u4pi alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_180)(void * sel, NSAccessibilityRulerMarkerType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_w4u4pi(id target, void * sel, NSAccessibilityRulerMarkerType arg1) {
  return ((_ProtocolTrampoline_180)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_141m1k3 : NSObject
@property (copy) id block;
@property void * arg0;
@property NSAccessibilitySortDirection arg1;
@end
@implementation _1vvdvpi_BlockArgs_141m1k3
@end

typedef void  (^_ListenerTrampoline_30)(void * arg0, NSAccessibilitySortDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_30 _1vvdvpi_wrapListenerBlock_141m1k3(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_30 weakSelfBlock = nil;
  _ListenerTrampoline_30 strongSelfBlock = [^void(void * arg0, NSAccessibilitySortDirection arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_141m1k3* args = [[_1vvdvpi_BlockArgs_141m1k3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_30)(void * waiter, void * arg0, NSAccessibilitySortDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_30 _1vvdvpi_wrapBlockingBlock_141m1k3(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_30, ^void(void * arg0, NSAccessibilitySortDirection arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_141m1k3* args = [[_1vvdvpi_BlockArgs_141m1k3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_141m1k3* args = [[_1vvdvpi_BlockArgs_141m1k3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_181)(void * sel, NSAccessibilitySortDirection arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_141m1k3(id target, void * sel, NSAccessibilitySortDirection arg1) {
  return ((_ProtocolTrampoline_181)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_12prxo1 : NSObject
@property (copy) id block;
@property void * arg0;
@property NSAccessibilityUnits arg1;
@end
@implementation _1vvdvpi_BlockArgs_12prxo1
@end

typedef void  (^_ListenerTrampoline_31)(void * arg0, NSAccessibilityUnits arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_31 _1vvdvpi_wrapListenerBlock_12prxo1(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_31 weakSelfBlock = nil;
  _ListenerTrampoline_31 strongSelfBlock = [^void(void * arg0, NSAccessibilityUnits arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_12prxo1* args = [[_1vvdvpi_BlockArgs_12prxo1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_31)(void * waiter, void * arg0, NSAccessibilityUnits arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_31 _1vvdvpi_wrapBlockingBlock_12prxo1(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_31, ^void(void * arg0, NSAccessibilityUnits arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_12prxo1* args = [[_1vvdvpi_BlockArgs_12prxo1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_12prxo1* args = [[_1vvdvpi_BlockArgs_12prxo1 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_182)(void * sel, NSAccessibilityUnits arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_12prxo1(id target, void * sel, NSAccessibilityUnits arg1) {
  return ((_ProtocolTrampoline_182)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_ayxzy9 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct _NSRange arg2;
@end
@implementation _1vvdvpi_BlockArgs_ayxzy9
@end

typedef void  (^_ListenerTrampoline_32)(void * arg0, id arg1, struct _NSRange arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_32 _1vvdvpi_wrapListenerBlock_ayxzy9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_32 weakSelfBlock = nil;
  _ListenerTrampoline_32 strongSelfBlock = [^void(void * arg0, id arg1, struct _NSRange arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ayxzy9* args = [[_1vvdvpi_BlockArgs_ayxzy9 alloc] init];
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

typedef void  (^_BlockingTrampoline_32)(void * waiter, void * arg0, id arg1, struct _NSRange arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_32 _1vvdvpi_wrapBlockingBlock_ayxzy9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_32, ^void(void * arg0, id arg1, struct _NSRange arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ayxzy9* args = [[_1vvdvpi_BlockArgs_ayxzy9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ayxzy9* args = [[_1vvdvpi_BlockArgs_ayxzy9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_183)(void * sel, id arg1, struct _NSRange arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_ayxzy9(id target, void * sel, id arg1, struct _NSRange arg2) {
  return ((_ProtocolTrampoline_183)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1lhuflb : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property float arg2;
@end
@implementation _1vvdvpi_BlockArgs_1lhuflb
@end

typedef void  (^_ListenerTrampoline_33)(void * arg0, id arg1, float arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_33 _1vvdvpi_wrapListenerBlock_1lhuflb(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_33 weakSelfBlock = nil;
  _ListenerTrampoline_33 strongSelfBlock = [^void(void * arg0, id arg1, float arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1lhuflb* args = [[_1vvdvpi_BlockArgs_1lhuflb alloc] init];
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

typedef void  (^_BlockingTrampoline_33)(void * waiter, void * arg0, id arg1, float arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_33 _1vvdvpi_wrapBlockingBlock_1lhuflb(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_33, ^void(void * arg0, id arg1, float arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1lhuflb* args = [[_1vvdvpi_BlockArgs_1lhuflb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1lhuflb* args = [[_1vvdvpi_BlockArgs_1lhuflb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_184)(void * sel, id arg1, float arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1lhuflb(id target, void * sel, id arg1, float arg2) {
  return ((_ProtocolTrampoline_184)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_fjrv01 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_fjrv01
@end

typedef void  (^_ListenerTrampoline_34)(void * arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_34 _1vvdvpi_wrapListenerBlock_fjrv01(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_34 weakSelfBlock = nil;
  _ListenerTrampoline_34 strongSelfBlock = [^void(void * arg0, id arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_fjrv01* args = [[_1vvdvpi_BlockArgs_fjrv01 alloc] init];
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

typedef void  (^_BlockingTrampoline_34)(void * waiter, void * arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_34 _1vvdvpi_wrapBlockingBlock_fjrv01(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_34, ^void(void * arg0, id arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_fjrv01* args = [[_1vvdvpi_BlockArgs_fjrv01 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_fjrv01* args = [[_1vvdvpi_BlockArgs_fjrv01 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_185)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_fjrv01(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_185)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1tz5yf : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_1tz5yf
@end

typedef void  (^_ListenerTrampoline_35)(void * arg0, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_35 _1vvdvpi_wrapListenerBlock_1tz5yf(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_35 weakSelfBlock = nil;
  _ListenerTrampoline_35 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1tz5yf* args = [[_1vvdvpi_BlockArgs_1tz5yf alloc] init];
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

typedef void  (^_BlockingTrampoline_35)(void * waiter, void * arg0, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_35 _1vvdvpi_wrapBlockingBlock_1tz5yf(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_35, ^void(void * arg0, id arg1, id arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1tz5yf* args = [[_1vvdvpi_BlockArgs_1tz5yf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1tz5yf* args = [[_1vvdvpi_BlockArgs_1tz5yf alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_186)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1tz5yf(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_186)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_terpf0 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGPoint arg3;
@property NSDragOperation arg4;
@end
@implementation _1vvdvpi_BlockArgs_terpf0
@end

typedef void  (^_ListenerTrampoline_36)(void * arg0, id arg1, id arg2, struct CGPoint arg3, NSDragOperation arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_36 _1vvdvpi_wrapListenerBlock_terpf0(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_36 weakSelfBlock = nil;
  _ListenerTrampoline_36 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGPoint arg3, NSDragOperation arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_terpf0* args = [[_1vvdvpi_BlockArgs_terpf0 alloc] init];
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

typedef void  (^_BlockingTrampoline_36)(void * waiter, void * arg0, id arg1, id arg2, struct CGPoint arg3, NSDragOperation arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_36 _1vvdvpi_wrapBlockingBlock_terpf0(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_36, ^void(void * arg0, id arg1, id arg2, struct CGPoint arg3, NSDragOperation arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_terpf0* args = [[_1vvdvpi_BlockArgs_terpf0 alloc] init];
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
      _1vvdvpi_BlockArgs_terpf0* args = [[_1vvdvpi_BlockArgs_terpf0 alloc] init];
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

typedef void  (^_ProtocolTrampoline_187)(void * sel, id arg1, id arg2, struct CGPoint arg3, NSDragOperation arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_terpf0(id target, void * sel, id arg1, id arg2, struct CGPoint arg3, NSDragOperation arg4) {
  return ((_ProtocolTrampoline_187)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1p4f14y : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGPoint arg3;
@property (strong) id arg4;
@property long arg5;
@end
@implementation _1vvdvpi_BlockArgs_1p4f14y
@end

typedef void  (^_ListenerTrampoline_37)(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4, long arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_37 _1vvdvpi_wrapListenerBlock_1p4f14y(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_37 weakSelfBlock = nil;
  _ListenerTrampoline_37 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4, long arg5) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1p4f14y* args = [[_1vvdvpi_BlockArgs_1p4f14y alloc] init];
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

typedef void  (^_BlockingTrampoline_37)(void * waiter, void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4, long arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_37 _1vvdvpi_wrapBlockingBlock_1p4f14y(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_37, ^void(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4, long arg5), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1p4f14y* args = [[_1vvdvpi_BlockArgs_1p4f14y alloc] init];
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
      _1vvdvpi_BlockArgs_1p4f14y* args = [[_1vvdvpi_BlockArgs_1p4f14y alloc] init];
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

typedef void  (^_ProtocolTrampoline_188)(void * sel, id arg1, id arg2, struct CGPoint arg3, id arg4, long arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1p4f14y(id target, void * sel, id arg1, id arg2, struct CGPoint arg3, id arg4, long arg5) {
  return ((_ProtocolTrampoline_188)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_98c27v : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property long arg2;
@property long arg3;
@end
@implementation _1vvdvpi_BlockArgs_98c27v
@end

typedef void  (^_ListenerTrampoline_38)(void * arg0, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_38 _1vvdvpi_wrapListenerBlock_98c27v(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_38 weakSelfBlock = nil;
  _ListenerTrampoline_38 strongSelfBlock = [^void(void * arg0, id arg1, long arg2, long arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_98c27v* args = [[_1vvdvpi_BlockArgs_98c27v alloc] init];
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

typedef void  (^_BlockingTrampoline_38)(void * waiter, void * arg0, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_38 _1vvdvpi_wrapBlockingBlock_98c27v(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_38, ^void(void * arg0, id arg1, long arg2, long arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_98c27v* args = [[_1vvdvpi_BlockArgs_98c27v alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_98c27v* args = [[_1vvdvpi_BlockArgs_98c27v alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_189)(void * sel, id arg1, long arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_98c27v(id target, void * sel, id arg1, long arg2, long arg3) {
  return ((_ProtocolTrampoline_189)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1wo7l1b : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property long arg2;
@property (strong) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_1wo7l1b
@end

typedef void  (^_ListenerTrampoline_39)(void * arg0, id arg1, long arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_39 _1vvdvpi_wrapListenerBlock_1wo7l1b(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_39 weakSelfBlock = nil;
  _ListenerTrampoline_39 strongSelfBlock = [^void(void * arg0, id arg1, long arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1wo7l1b* args = [[_1vvdvpi_BlockArgs_1wo7l1b alloc] init];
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

typedef void  (^_BlockingTrampoline_39)(void * waiter, void * arg0, id arg1, long arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_39 _1vvdvpi_wrapBlockingBlock_1wo7l1b(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_39, ^void(void * arg0, id arg1, long arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1wo7l1b* args = [[_1vvdvpi_BlockArgs_1wo7l1b alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1wo7l1b* args = [[_1vvdvpi_BlockArgs_1wo7l1b alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_190)(void * sel, id arg1, long arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1wo7l1b(id target, void * sel, id arg1, long arg2, id arg3) {
  return ((_ProtocolTrampoline_190)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1xqzua9 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property long arg3;
@property long arg4;
@end
@implementation _1vvdvpi_BlockArgs_1xqzua9
@end

typedef void  (^_ListenerTrampoline_40)(void * arg0, id arg1, id arg2, long arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_40 _1vvdvpi_wrapListenerBlock_1xqzua9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_40 weakSelfBlock = nil;
  _ListenerTrampoline_40 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, long arg3, long arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1xqzua9* args = [[_1vvdvpi_BlockArgs_1xqzua9 alloc] init];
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

typedef void  (^_BlockingTrampoline_40)(void * waiter, void * arg0, id arg1, id arg2, long arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_40 _1vvdvpi_wrapBlockingBlock_1xqzua9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_40, ^void(void * arg0, id arg1, id arg2, long arg3, long arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1xqzua9* args = [[_1vvdvpi_BlockArgs_1xqzua9 alloc] init];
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
      _1vvdvpi_BlockArgs_1xqzua9* args = [[_1vvdvpi_BlockArgs_1xqzua9 alloc] init];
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

typedef void  (^_ProtocolTrampoline_191)(void * sel, id arg1, id arg2, long arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1xqzua9(id target, void * sel, id arg1, id arg2, long arg3, long arg4) {
  return ((_ProtocolTrampoline_191)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1wp3it5 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property long arg2;
@end
@implementation _1vvdvpi_BlockArgs_1wp3it5
@end

typedef void  (^_ListenerTrampoline_41)(void * arg0, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_41 _1vvdvpi_wrapListenerBlock_1wp3it5(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_41 weakSelfBlock = nil;
  _ListenerTrampoline_41 strongSelfBlock = [^void(void * arg0, id arg1, long arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1wp3it5* args = [[_1vvdvpi_BlockArgs_1wp3it5 alloc] init];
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

typedef void  (^_BlockingTrampoline_41)(void * waiter, void * arg0, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_41 _1vvdvpi_wrapBlockingBlock_1wp3it5(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_41, ^void(void * arg0, id arg1, long arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1wp3it5* args = [[_1vvdvpi_BlockArgs_1wp3it5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1wp3it5* args = [[_1vvdvpi_BlockArgs_1wp3it5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_192)(void * sel, id arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1wp3it5(id target, void * sel, id arg1, long arg2) {
  return ((_ProtocolTrampoline_192)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_zzthnb : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property BOOL arg2;
@end
@implementation _1vvdvpi_BlockArgs_zzthnb
@end

typedef void  (^_ListenerTrampoline_42)(void * arg0, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_42 _1vvdvpi_wrapListenerBlock_zzthnb(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_42 weakSelfBlock = nil;
  _ListenerTrampoline_42 strongSelfBlock = [^void(void * arg0, id arg1, BOOL arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_zzthnb* args = [[_1vvdvpi_BlockArgs_zzthnb alloc] init];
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

typedef void  (^_BlockingTrampoline_42)(void * waiter, void * arg0, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_42 _1vvdvpi_wrapBlockingBlock_zzthnb(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_42, ^void(void * arg0, id arg1, BOOL arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_zzthnb* args = [[_1vvdvpi_BlockArgs_zzthnb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_zzthnb* args = [[_1vvdvpi_BlockArgs_zzthnb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_193)(void * sel, id arg1, BOOL arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_zzthnb(id target, void * sel, id arg1, BOOL arg2) {
  return ((_ProtocolTrampoline_193)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_p8wmus : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGPoint arg3;
@property (strong) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_p8wmus
@end

typedef void  (^_ListenerTrampoline_43)(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_43 _1vvdvpi_wrapListenerBlock_p8wmus(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_43 weakSelfBlock = nil;
  _ListenerTrampoline_43 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_p8wmus* args = [[_1vvdvpi_BlockArgs_p8wmus alloc] init];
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

typedef void  (^_BlockingTrampoline_43)(void * waiter, void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_43 _1vvdvpi_wrapBlockingBlock_p8wmus(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_43, ^void(void * arg0, id arg1, id arg2, struct CGPoint arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_p8wmus* args = [[_1vvdvpi_BlockArgs_p8wmus alloc] init];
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
      _1vvdvpi_BlockArgs_p8wmus* args = [[_1vvdvpi_BlockArgs_p8wmus alloc] init];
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

typedef void  (^_ProtocolTrampoline_194)(void * sel, id arg1, id arg2, struct CGPoint arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_p8wmus(id target, void * sel, id arg1, id arg2, struct CGPoint arg3, id arg4) {
  return ((_ProtocolTrampoline_194)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_6n3nb9 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property NSCollectionViewItemHighlightState arg3;
@end
@implementation _1vvdvpi_BlockArgs_6n3nb9
@end

typedef void  (^_ListenerTrampoline_44)(void * arg0, id arg1, id arg2, NSCollectionViewItemHighlightState arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_44 _1vvdvpi_wrapListenerBlock_6n3nb9(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_44 weakSelfBlock = nil;
  _ListenerTrampoline_44 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, NSCollectionViewItemHighlightState arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_6n3nb9* args = [[_1vvdvpi_BlockArgs_6n3nb9 alloc] init];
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

typedef void  (^_BlockingTrampoline_44)(void * waiter, void * arg0, id arg1, id arg2, NSCollectionViewItemHighlightState arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_44 _1vvdvpi_wrapBlockingBlock_6n3nb9(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_44, ^void(void * arg0, id arg1, id arg2, NSCollectionViewItemHighlightState arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_6n3nb9* args = [[_1vvdvpi_BlockArgs_6n3nb9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_6n3nb9* args = [[_1vvdvpi_BlockArgs_6n3nb9 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_195)(void * sel, id arg1, id arg2, NSCollectionViewItemHighlightState arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_6n3nb9(id target, void * sel, id arg1, id arg2, NSCollectionViewItemHighlightState arg3) {
  return ((_ProtocolTrampoline_195)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_8jfq1p : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_8jfq1p
@end

typedef void  (^_ListenerTrampoline_45)(void * arg0, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_45 _1vvdvpi_wrapListenerBlock_8jfq1p(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_45 weakSelfBlock = nil;
  _ListenerTrampoline_45 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_8jfq1p* args = [[_1vvdvpi_BlockArgs_8jfq1p alloc] init];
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

typedef void  (^_BlockingTrampoline_45)(void * waiter, void * arg0, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_45 _1vvdvpi_wrapBlockingBlock_8jfq1p(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_45, ^void(void * arg0, id arg1, id arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_8jfq1p* args = [[_1vvdvpi_BlockArgs_8jfq1p alloc] init];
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
      _1vvdvpi_BlockArgs_8jfq1p* args = [[_1vvdvpi_BlockArgs_8jfq1p alloc] init];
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

typedef void  (^_ProtocolTrampoline_196)(void * sel, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_8jfq1p(id target, void * sel, id arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_196)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_jnbfgk : NSObject
@property (copy) id block;
@property void * arg0;
@property NSColorPanelMode arg1;
@end
@implementation _1vvdvpi_BlockArgs_jnbfgk
@end

typedef void  (^_ListenerTrampoline_46)(void * arg0, NSColorPanelMode arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_46 _1vvdvpi_wrapListenerBlock_jnbfgk(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_46 weakSelfBlock = nil;
  _ListenerTrampoline_46 strongSelfBlock = [^void(void * arg0, NSColorPanelMode arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_jnbfgk* args = [[_1vvdvpi_BlockArgs_jnbfgk alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_46)(void * waiter, void * arg0, NSColorPanelMode arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_46 _1vvdvpi_wrapBlockingBlock_jnbfgk(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_46, ^void(void * arg0, NSColorPanelMode arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_jnbfgk* args = [[_1vvdvpi_BlockArgs_jnbfgk alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_jnbfgk* args = [[_1vvdvpi_BlockArgs_jnbfgk alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_197)(void * sel, NSColorPanelMode arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_jnbfgk(id target, void * sel, NSColorPanelMode arg1) {
  return ((_ProtocolTrampoline_197)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_thq3a7 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property id __autoreleasing * arg2;
@property double * arg3;
@end
@implementation _1vvdvpi_BlockArgs_thq3a7
@end

typedef void  (^_ListenerTrampoline_47)(void * arg0, id arg1, id * arg2, double * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_47 _1vvdvpi_wrapListenerBlock_thq3a7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_47 weakSelfBlock = nil;
  _ListenerTrampoline_47 strongSelfBlock = [^void(void * arg0, id arg1, id * arg2, double * arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_thq3a7* args = [[_1vvdvpi_BlockArgs_thq3a7 alloc] init];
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

typedef void  (^_BlockingTrampoline_47)(void * waiter, void * arg0, id arg1, id * arg2, double * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_47 _1vvdvpi_wrapBlockingBlock_thq3a7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_47, ^void(void * arg0, id arg1, id * arg2, double * arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_thq3a7* args = [[_1vvdvpi_BlockArgs_thq3a7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_thq3a7* args = [[_1vvdvpi_BlockArgs_thq3a7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_198)(void * sel, id arg1, id * arg2, double * arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_thq3a7(id target, void * sel, id arg1, id * arg2, double * arg3) {
  return ((_ProtocolTrampoline_198)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_qh4ic4 : NSObject
@property (copy) id block;
@property void * arg0;
@property NSDraggingFormation arg1;
@end
@implementation _1vvdvpi_BlockArgs_qh4ic4
@end

typedef void  (^_ListenerTrampoline_48)(void * arg0, NSDraggingFormation arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_48 _1vvdvpi_wrapListenerBlock_qh4ic4(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_48 weakSelfBlock = nil;
  _ListenerTrampoline_48 strongSelfBlock = [^void(void * arg0, NSDraggingFormation arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_qh4ic4* args = [[_1vvdvpi_BlockArgs_qh4ic4 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_48)(void * waiter, void * arg0, NSDraggingFormation arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_48 _1vvdvpi_wrapBlockingBlock_qh4ic4(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_48, ^void(void * arg0, NSDraggingFormation arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_qh4ic4* args = [[_1vvdvpi_BlockArgs_qh4ic4 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_qh4ic4* args = [[_1vvdvpi_BlockArgs_qh4ic4 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_199)(void * sel, NSDraggingFormation arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_qh4ic4(id target, void * sel, NSDraggingFormation arg1) {
  return ((_ProtocolTrampoline_199)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_133d9cm : NSObject
@property (copy) id block;
@property void * arg0;
@property NSDraggingItemEnumerationOptions arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@property (copy) id arg5;
@end
@implementation _1vvdvpi_BlockArgs_133d9cm
@end

typedef void  (^_ListenerTrampoline_49)(void * arg0, NSDraggingItemEnumerationOptions arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_49 _1vvdvpi_wrapListenerBlock_133d9cm(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_49 weakSelfBlock = nil;
  _ListenerTrampoline_49 strongSelfBlock = [^void(void * arg0, NSDraggingItemEnumerationOptions arg1, id arg2, id arg3, id arg4, id arg5) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_133d9cm* args = [[_1vvdvpi_BlockArgs_133d9cm alloc] init];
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

typedef void  (^_BlockingTrampoline_49)(void * waiter, void * arg0, NSDraggingItemEnumerationOptions arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_49 _1vvdvpi_wrapBlockingBlock_133d9cm(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_49, ^void(void * arg0, NSDraggingItemEnumerationOptions arg1, id arg2, id arg3, id arg4, id arg5), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_133d9cm* args = [[_1vvdvpi_BlockArgs_133d9cm alloc] init];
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
      _1vvdvpi_BlockArgs_133d9cm* args = [[_1vvdvpi_BlockArgs_133d9cm alloc] init];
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

typedef void  (^_ProtocolTrampoline_200)(void * sel, NSDraggingItemEnumerationOptions arg1, id arg2, id arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_133d9cm(id target, void * sel, NSDraggingItemEnumerationOptions arg1, id arg2, id arg3, id arg4, id arg5) {
  return ((_ProtocolTrampoline_200)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1b63vg4 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGPoint arg2;
@end
@implementation _1vvdvpi_BlockArgs_1b63vg4
@end

typedef void  (^_ListenerTrampoline_50)(void * arg0, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_50 _1vvdvpi_wrapListenerBlock_1b63vg4(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_50 weakSelfBlock = nil;
  _ListenerTrampoline_50 strongSelfBlock = [^void(void * arg0, id arg1, struct CGPoint arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1b63vg4* args = [[_1vvdvpi_BlockArgs_1b63vg4 alloc] init];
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

typedef void  (^_BlockingTrampoline_50)(void * waiter, void * arg0, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_50 _1vvdvpi_wrapBlockingBlock_1b63vg4(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_50, ^void(void * arg0, id arg1, struct CGPoint arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1b63vg4* args = [[_1vvdvpi_BlockArgs_1b63vg4 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1b63vg4* args = [[_1vvdvpi_BlockArgs_1b63vg4 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_201)(void * sel, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1b63vg4(id target, void * sel, id arg1, struct CGPoint arg2) {
  return ((_ProtocolTrampoline_201)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_mg31sm : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGPoint arg2;
@property NSDragOperation arg3;
@end
@implementation _1vvdvpi_BlockArgs_mg31sm
@end

typedef void  (^_ListenerTrampoline_51)(void * arg0, id arg1, struct CGPoint arg2, NSDragOperation arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_51 _1vvdvpi_wrapListenerBlock_mg31sm(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_51 weakSelfBlock = nil;
  _ListenerTrampoline_51 strongSelfBlock = [^void(void * arg0, id arg1, struct CGPoint arg2, NSDragOperation arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_mg31sm* args = [[_1vvdvpi_BlockArgs_mg31sm alloc] init];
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

typedef void  (^_BlockingTrampoline_51)(void * waiter, void * arg0, id arg1, struct CGPoint arg2, NSDragOperation arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_51 _1vvdvpi_wrapBlockingBlock_mg31sm(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_51, ^void(void * arg0, id arg1, struct CGPoint arg2, NSDragOperation arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_mg31sm* args = [[_1vvdvpi_BlockArgs_mg31sm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_mg31sm* args = [[_1vvdvpi_BlockArgs_mg31sm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_202)(void * sel, id arg1, struct CGPoint arg2, NSDragOperation arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_mg31sm(id target, void * sel, id arg1, struct CGPoint arg2, NSDragOperation arg3) {
  return ((_ProtocolTrampoline_202)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_bklti2 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (copy) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_bklti2
@end

typedef void  (^_ListenerTrampoline_52)(void * arg0, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_52 _1vvdvpi_wrapListenerBlock_bklti2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_52 weakSelfBlock = nil;
  _ListenerTrampoline_52 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_bklti2* args = [[_1vvdvpi_BlockArgs_bklti2 alloc] init];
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

typedef void  (^_BlockingTrampoline_52)(void * waiter, void * arg0, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_52 _1vvdvpi_wrapBlockingBlock_bklti2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_52, ^void(void * arg0, id arg1, id arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_bklti2* args = [[_1vvdvpi_BlockArgs_bklti2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_bklti2* args = [[_1vvdvpi_BlockArgs_bklti2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_203)(void * sel, id arg1, id arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_bklti2(id target, void * sel, id arg1, id arg2, id arg3) {
  return ((_ProtocolTrampoline_203)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_6ifcc1 : NSObject
@property (copy) id block;
@property void * arg0;
@property unsigned * arg1;
@property unsigned long arg2;
@property unsigned long arg3;
@property unsigned long arg4;
@end
@implementation _1vvdvpi_BlockArgs_6ifcc1
@end

typedef void  (^_ListenerTrampoline_53)(void * arg0, unsigned * arg1, unsigned long arg2, unsigned long arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_53 _1vvdvpi_wrapListenerBlock_6ifcc1(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_53 weakSelfBlock = nil;
  _ListenerTrampoline_53 strongSelfBlock = [^void(void * arg0, unsigned * arg1, unsigned long arg2, unsigned long arg3, unsigned long arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_6ifcc1* args = [[_1vvdvpi_BlockArgs_6ifcc1 alloc] init];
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

typedef void  (^_BlockingTrampoline_53)(void * waiter, void * arg0, unsigned * arg1, unsigned long arg2, unsigned long arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_53 _1vvdvpi_wrapBlockingBlock_6ifcc1(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_53, ^void(void * arg0, unsigned * arg1, unsigned long arg2, unsigned long arg3, unsigned long arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_6ifcc1* args = [[_1vvdvpi_BlockArgs_6ifcc1 alloc] init];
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
      _1vvdvpi_BlockArgs_6ifcc1* args = [[_1vvdvpi_BlockArgs_6ifcc1 alloc] init];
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

typedef void  (^_ProtocolTrampoline_204)(void * sel, unsigned * arg1, unsigned long arg2, unsigned long arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_6ifcc1(id target, void * sel, unsigned * arg1, unsigned long arg2, unsigned long arg3, unsigned long arg4) {
  return ((_ProtocolTrampoline_204)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_gjex3c : NSObject
@property (copy) id block;
@property void * arg0;
@property NSHapticFeedbackPattern arg1;
@property NSHapticFeedbackPerformanceTime arg2;
@end
@implementation _1vvdvpi_BlockArgs_gjex3c
@end

typedef void  (^_ListenerTrampoline_54)(void * arg0, NSHapticFeedbackPattern arg1, NSHapticFeedbackPerformanceTime arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_54 _1vvdvpi_wrapListenerBlock_gjex3c(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_54 weakSelfBlock = nil;
  _ListenerTrampoline_54 strongSelfBlock = [^void(void * arg0, NSHapticFeedbackPattern arg1, NSHapticFeedbackPerformanceTime arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_gjex3c* args = [[_1vvdvpi_BlockArgs_gjex3c alloc] init];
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

typedef void  (^_BlockingTrampoline_54)(void * waiter, void * arg0, NSHapticFeedbackPattern arg1, NSHapticFeedbackPerformanceTime arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_54 _1vvdvpi_wrapBlockingBlock_gjex3c(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_54, ^void(void * arg0, NSHapticFeedbackPattern arg1, NSHapticFeedbackPerformanceTime arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_gjex3c* args = [[_1vvdvpi_BlockArgs_gjex3c alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_gjex3c* args = [[_1vvdvpi_BlockArgs_gjex3c alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_205)(void * sel, NSHapticFeedbackPattern arg1, NSHapticFeedbackPerformanceTime arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_gjex3c(id target, void * sel, NSHapticFeedbackPattern arg1, NSHapticFeedbackPerformanceTime arg2) {
  return ((_ProtocolTrampoline_205)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_rwrcyp : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property NSImageLoadStatus arg3;
@end
@implementation _1vvdvpi_BlockArgs_rwrcyp
@end

typedef void  (^_ListenerTrampoline_55)(void * arg0, id arg1, id arg2, NSImageLoadStatus arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_55 _1vvdvpi_wrapListenerBlock_rwrcyp(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_55 weakSelfBlock = nil;
  _ListenerTrampoline_55 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, NSImageLoadStatus arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_rwrcyp* args = [[_1vvdvpi_BlockArgs_rwrcyp alloc] init];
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

typedef void  (^_BlockingTrampoline_55)(void * waiter, void * arg0, id arg1, id arg2, NSImageLoadStatus arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_55 _1vvdvpi_wrapBlockingBlock_rwrcyp(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_55, ^void(void * arg0, id arg1, id arg2, NSImageLoadStatus arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_rwrcyp* args = [[_1vvdvpi_BlockArgs_rwrcyp alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_rwrcyp* args = [[_1vvdvpi_BlockArgs_rwrcyp alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_206)(void * sel, id arg1, id arg2, NSImageLoadStatus arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_rwrcyp(id target, void * sel, id arg1, id arg2, NSImageLoadStatus arg3) {
  return ((_ProtocolTrampoline_206)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_e6jln7 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property long arg3;
@end
@implementation _1vvdvpi_BlockArgs_e6jln7
@end

typedef void  (^_ListenerTrampoline_56)(void * arg0, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_56 _1vvdvpi_wrapListenerBlock_e6jln7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_56 weakSelfBlock = nil;
  _ListenerTrampoline_56 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, long arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_e6jln7* args = [[_1vvdvpi_BlockArgs_e6jln7 alloc] init];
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

typedef void  (^_BlockingTrampoline_56)(void * waiter, void * arg0, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_56 _1vvdvpi_wrapBlockingBlock_e6jln7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_56, ^void(void * arg0, id arg1, id arg2, long arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_e6jln7* args = [[_1vvdvpi_BlockArgs_e6jln7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_e6jln7* args = [[_1vvdvpi_BlockArgs_e6jln7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_207)(void * sel, id arg1, id arg2, long arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_e6jln7(id target, void * sel, id arg1, id arg2, long arg3) {
  return ((_ProtocolTrampoline_207)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_unr2j3 : NSObject
@property (copy) id block;
@property void * arg0;
@property long arg1;
@end
@implementation _1vvdvpi_BlockArgs_unr2j3
@end

typedef void  (^_ListenerTrampoline_57)(void * arg0, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_57 _1vvdvpi_wrapListenerBlock_unr2j3(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_57 weakSelfBlock = nil;
  _ListenerTrampoline_57 strongSelfBlock = [^void(void * arg0, long arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_unr2j3* args = [[_1vvdvpi_BlockArgs_unr2j3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_57)(void * waiter, void * arg0, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_57 _1vvdvpi_wrapBlockingBlock_unr2j3(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_57, ^void(void * arg0, long arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_unr2j3* args = [[_1vvdvpi_BlockArgs_unr2j3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_unr2j3* args = [[_1vvdvpi_BlockArgs_unr2j3 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_208)(void * sel, long arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_unr2j3(id target, void * sel, long arg1) {
  return ((_ProtocolTrampoline_208)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_ibwj1q : NSObject
@property (copy) id block;
@property void * arg0;
@property long arg1;
@property long arg2;
@property unsigned long arg3;
@end
@implementation _1vvdvpi_BlockArgs_ibwj1q
@end

typedef void  (^_ListenerTrampoline_58)(void * arg0, long arg1, long arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_58 _1vvdvpi_wrapListenerBlock_ibwj1q(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_58 weakSelfBlock = nil;
  _ListenerTrampoline_58 strongSelfBlock = [^void(void * arg0, long arg1, long arg2, unsigned long arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ibwj1q* args = [[_1vvdvpi_BlockArgs_ibwj1q alloc] init];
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

typedef void  (^_BlockingTrampoline_58)(void * waiter, void * arg0, long arg1, long arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_58 _1vvdvpi_wrapBlockingBlock_ibwj1q(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_58, ^void(void * arg0, long arg1, long arg2, unsigned long arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ibwj1q* args = [[_1vvdvpi_BlockArgs_ibwj1q alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ibwj1q* args = [[_1vvdvpi_BlockArgs_ibwj1q alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_209)(void * sel, long arg1, long arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_ibwj1q(id target, void * sel, long arg1, long arg2, unsigned long arg3) {
  return ((_ProtocolTrampoline_209)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_13mvetb : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGSize arg3;
@end
@implementation _1vvdvpi_BlockArgs_13mvetb
@end

typedef void  (^_ListenerTrampoline_59)(void * arg0, id arg1, id arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_59 _1vvdvpi_wrapListenerBlock_13mvetb(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_59 weakSelfBlock = nil;
  _ListenerTrampoline_59 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGSize arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_13mvetb* args = [[_1vvdvpi_BlockArgs_13mvetb alloc] init];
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

typedef void  (^_BlockingTrampoline_59)(void * waiter, void * arg0, id arg1, id arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_59 _1vvdvpi_wrapBlockingBlock_13mvetb(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_59, ^void(void * arg0, id arg1, id arg2, struct CGSize arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_13mvetb* args = [[_1vvdvpi_BlockArgs_13mvetb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_13mvetb* args = [[_1vvdvpi_BlockArgs_13mvetb alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_210)(void * sel, id arg1, id arg2, struct CGSize arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_13mvetb(id target, void * sel, id arg1, id arg2, struct CGSize arg3) {
  return ((_ProtocolTrampoline_210)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_8acz2h : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property BOOL arg3;
@end
@implementation _1vvdvpi_BlockArgs_8acz2h
@end

typedef void  (^_ListenerTrampoline_60)(void * arg0, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_60 _1vvdvpi_wrapListenerBlock_8acz2h(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_60 weakSelfBlock = nil;
  _ListenerTrampoline_60 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, BOOL arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_8acz2h* args = [[_1vvdvpi_BlockArgs_8acz2h alloc] init];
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

typedef void  (^_BlockingTrampoline_60)(void * waiter, void * arg0, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_60 _1vvdvpi_wrapBlockingBlock_8acz2h(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_60, ^void(void * arg0, id arg1, id arg2, BOOL arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_8acz2h* args = [[_1vvdvpi_BlockArgs_8acz2h alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_8acz2h* args = [[_1vvdvpi_BlockArgs_8acz2h alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_211)(void * sel, id arg1, id arg2, BOOL arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_8acz2h(id target, void * sel, id arg1, id arg2, BOOL arg3) {
  return ((_ProtocolTrampoline_211)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1bktu2 : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGPoint arg1;
@end
@implementation _1vvdvpi_BlockArgs_1bktu2
@end

typedef void  (^_ListenerTrampoline_61)(void * arg0, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_61 _1vvdvpi_wrapListenerBlock_1bktu2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_61 weakSelfBlock = nil;
  _ListenerTrampoline_61 strongSelfBlock = [^void(void * arg0, struct CGPoint arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1bktu2* args = [[_1vvdvpi_BlockArgs_1bktu2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_61)(void * waiter, void * arg0, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_61 _1vvdvpi_wrapBlockingBlock_1bktu2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_61, ^void(void * arg0, struct CGPoint arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1bktu2* args = [[_1vvdvpi_BlockArgs_1bktu2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1bktu2* args = [[_1vvdvpi_BlockArgs_1bktu2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_212)(void * sel, struct CGPoint arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1bktu2(id target, void * sel, struct CGPoint arg1) {
  return ((_ProtocolTrampoline_212)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_xpqfd7 : NSObject
@property (copy) id block;
@property void * arg0;
@property struct _NSRange arg1;
@end
@implementation _1vvdvpi_BlockArgs_xpqfd7
@end

typedef void  (^_ListenerTrampoline_62)(void * arg0, struct _NSRange arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_62 _1vvdvpi_wrapListenerBlock_xpqfd7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_62 weakSelfBlock = nil;
  _ListenerTrampoline_62 strongSelfBlock = [^void(void * arg0, struct _NSRange arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_xpqfd7* args = [[_1vvdvpi_BlockArgs_xpqfd7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_62)(void * waiter, void * arg0, struct _NSRange arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_62 _1vvdvpi_wrapBlockingBlock_xpqfd7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_62, ^void(void * arg0, struct _NSRange arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_xpqfd7* args = [[_1vvdvpi_BlockArgs_xpqfd7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_xpqfd7* args = [[_1vvdvpi_BlockArgs_xpqfd7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_213)(void * sel, struct _NSRange arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_xpqfd7(id target, void * sel, struct _NSRange arg1) {
  return ((_ProtocolTrampoline_213)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1f6txb5 : NSObject
@property (copy) id block;
@property void * arg0;
@property struct _NSRange arg1;
@property (strong) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_1f6txb5
@end

typedef void  (^_ListenerTrampoline_63)(void * arg0, struct _NSRange arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_63 _1vvdvpi_wrapListenerBlock_1f6txb5(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_63 weakSelfBlock = nil;
  _ListenerTrampoline_63 strongSelfBlock = [^void(void * arg0, struct _NSRange arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1f6txb5* args = [[_1vvdvpi_BlockArgs_1f6txb5 alloc] init];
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

typedef void  (^_BlockingTrampoline_63)(void * waiter, void * arg0, struct _NSRange arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_63 _1vvdvpi_wrapBlockingBlock_1f6txb5(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_63, ^void(void * arg0, struct _NSRange arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1f6txb5* args = [[_1vvdvpi_BlockArgs_1f6txb5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1f6txb5* args = [[_1vvdvpi_BlockArgs_1f6txb5 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_214)(void * sel, struct _NSRange arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1f6txb5(id target, void * sel, struct _NSRange arg1, id arg2) {
  return ((_ProtocolTrampoline_214)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1e49sma : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGRect arg1;
@end
@implementation _1vvdvpi_BlockArgs_1e49sma
@end

typedef void  (^_ListenerTrampoline_64)(void * arg0, struct CGRect arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_64 _1vvdvpi_wrapListenerBlock_1e49sma(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_64 weakSelfBlock = nil;
  _ListenerTrampoline_64 strongSelfBlock = [^void(void * arg0, struct CGRect arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1e49sma* args = [[_1vvdvpi_BlockArgs_1e49sma alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_64)(void * waiter, void * arg0, struct CGRect arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_64 _1vvdvpi_wrapBlockingBlock_1e49sma(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_64, ^void(void * arg0, struct CGRect arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1e49sma* args = [[_1vvdvpi_BlockArgs_1e49sma alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1e49sma* args = [[_1vvdvpi_BlockArgs_1e49sma alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_215)(void * sel, struct CGRect arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1e49sma(id target, void * sel, struct CGRect arg1) {
  return ((_ProtocolTrampoline_215)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_5r0qjk : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGRect arg1;
@property (strong) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_5r0qjk
@end

typedef void  (^_ListenerTrampoline_65)(void * arg0, struct CGRect arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_65 _1vvdvpi_wrapListenerBlock_5r0qjk(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_65 weakSelfBlock = nil;
  _ListenerTrampoline_65 strongSelfBlock = [^void(void * arg0, struct CGRect arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_5r0qjk* args = [[_1vvdvpi_BlockArgs_5r0qjk alloc] init];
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

typedef void  (^_BlockingTrampoline_65)(void * waiter, void * arg0, struct CGRect arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_65 _1vvdvpi_wrapBlockingBlock_5r0qjk(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_65, ^void(void * arg0, struct CGRect arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_5r0qjk* args = [[_1vvdvpi_BlockArgs_5r0qjk alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_5r0qjk* args = [[_1vvdvpi_BlockArgs_5r0qjk alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_216)(void * sel, struct CGRect arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_5r0qjk(id target, void * sel, struct CGRect arg1, id arg2) {
  return ((_ProtocolTrampoline_216)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_772a45 : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGRect arg1;
@property (strong) id arg2;
@property unsigned long arg3;
@end
@implementation _1vvdvpi_BlockArgs_772a45
@end

typedef void  (^_ListenerTrampoline_66)(void * arg0, struct CGRect arg1, id arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_66 _1vvdvpi_wrapListenerBlock_772a45(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_66 weakSelfBlock = nil;
  _ListenerTrampoline_66 strongSelfBlock = [^void(void * arg0, struct CGRect arg1, id arg2, unsigned long arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_772a45* args = [[_1vvdvpi_BlockArgs_772a45 alloc] init];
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

typedef void  (^_BlockingTrampoline_66)(void * waiter, void * arg0, struct CGRect arg1, id arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_66 _1vvdvpi_wrapBlockingBlock_772a45(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_66, ^void(void * arg0, struct CGRect arg1, id arg2, unsigned long arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_772a45* args = [[_1vvdvpi_BlockArgs_772a45 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_772a45* args = [[_1vvdvpi_BlockArgs_772a45 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_217)(void * sel, struct CGRect arg1, id arg2, unsigned long arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_772a45(id target, void * sel, struct CGRect arg1, id arg2, unsigned long arg3) {
  return ((_ProtocolTrampoline_217)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1gzvlvv : NSObject
@property (copy) id block;
@property void * arg0;
@property struct CGRect arg1;
@property (strong) id arg2;
@property unsigned long arg3;
@property (strong) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_1gzvlvv
@end

typedef void  (^_ListenerTrampoline_67)(void * arg0, struct CGRect arg1, id arg2, unsigned long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_67 _1vvdvpi_wrapListenerBlock_1gzvlvv(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_67 weakSelfBlock = nil;
  _ListenerTrampoline_67 strongSelfBlock = [^void(void * arg0, struct CGRect arg1, id arg2, unsigned long arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1gzvlvv* args = [[_1vvdvpi_BlockArgs_1gzvlvv alloc] init];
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

typedef void  (^_BlockingTrampoline_67)(void * waiter, void * arg0, struct CGRect arg1, id arg2, unsigned long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_67 _1vvdvpi_wrapBlockingBlock_1gzvlvv(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_67, ^void(void * arg0, struct CGRect arg1, id arg2, unsigned long arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1gzvlvv* args = [[_1vvdvpi_BlockArgs_1gzvlvv alloc] init];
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
      _1vvdvpi_BlockArgs_1gzvlvv* args = [[_1vvdvpi_BlockArgs_1gzvlvv alloc] init];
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

typedef void  (^_ProtocolTrampoline_218)(void * sel, struct CGRect arg1, id arg2, unsigned long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1gzvlvv(id target, void * sel, struct CGRect arg1, id arg2, unsigned long arg3, id arg4) {
  return ((_ProtocolTrampoline_218)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_laniev : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct _NSRange arg2;
@property (strong) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_laniev
@end

typedef void  (^_ListenerTrampoline_68)(void * arg0, id arg1, struct _NSRange arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_68 _1vvdvpi_wrapListenerBlock_laniev(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_68 weakSelfBlock = nil;
  _ListenerTrampoline_68 strongSelfBlock = [^void(void * arg0, id arg1, struct _NSRange arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_laniev* args = [[_1vvdvpi_BlockArgs_laniev alloc] init];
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

typedef void  (^_BlockingTrampoline_68)(void * waiter, void * arg0, id arg1, struct _NSRange arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_68 _1vvdvpi_wrapBlockingBlock_laniev(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_68, ^void(void * arg0, id arg1, struct _NSRange arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_laniev* args = [[_1vvdvpi_BlockArgs_laniev alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_laniev* args = [[_1vvdvpi_BlockArgs_laniev alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_219)(void * sel, id arg1, struct _NSRange arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_laniev(id target, void * sel, id arg1, struct _NSRange arg2, id arg3) {
  return ((_ProtocolTrampoline_219)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_dgt0w8 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property unsigned long arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_dgt0w8
@end

typedef void  (^_ListenerTrampoline_69)(void * arg0, id arg1, unsigned long arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_69 _1vvdvpi_wrapListenerBlock_dgt0w8(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_69 weakSelfBlock = nil;
  _ListenerTrampoline_69 strongSelfBlock = [^void(void * arg0, id arg1, unsigned long arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_dgt0w8* args = [[_1vvdvpi_BlockArgs_dgt0w8 alloc] init];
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

typedef void  (^_BlockingTrampoline_69)(void * waiter, void * arg0, id arg1, unsigned long arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_69 _1vvdvpi_wrapBlockingBlock_dgt0w8(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_69, ^void(void * arg0, id arg1, unsigned long arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_dgt0w8* args = [[_1vvdvpi_BlockArgs_dgt0w8 alloc] init];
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
      _1vvdvpi_BlockArgs_dgt0w8* args = [[_1vvdvpi_BlockArgs_dgt0w8 alloc] init];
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

typedef void  (^_ProtocolTrampoline_220)(void * sel, id arg1, unsigned long arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_dgt0w8(id target, void * sel, id arg1, unsigned long arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_220)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_g16len : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property short arg2;
@end
@implementation _1vvdvpi_BlockArgs_g16len
@end

typedef void  (^_ListenerTrampoline_70)(void * arg0, id arg1, short arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_70 _1vvdvpi_wrapListenerBlock_g16len(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_70 weakSelfBlock = nil;
  _ListenerTrampoline_70 strongSelfBlock = [^void(void * arg0, id arg1, short arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_g16len* args = [[_1vvdvpi_BlockArgs_g16len alloc] init];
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

typedef void  (^_BlockingTrampoline_70)(void * waiter, void * arg0, id arg1, short arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_70 _1vvdvpi_wrapBlockingBlock_g16len(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_70, ^void(void * arg0, id arg1, short arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_g16len* args = [[_1vvdvpi_BlockArgs_g16len alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_g16len* args = [[_1vvdvpi_BlockArgs_g16len alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_221)(void * sel, id arg1, short arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_g16len(id target, void * sel, id arg1, short arg2) {
  return ((_ProtocolTrampoline_221)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_7llvxl : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGSize arg2;
@end
@implementation _1vvdvpi_BlockArgs_7llvxl
@end

typedef void  (^_ListenerTrampoline_71)(void * arg0, id arg1, struct CGSize arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_71 _1vvdvpi_wrapListenerBlock_7llvxl(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_71 weakSelfBlock = nil;
  _ListenerTrampoline_71 strongSelfBlock = [^void(void * arg0, id arg1, struct CGSize arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_7llvxl* args = [[_1vvdvpi_BlockArgs_7llvxl alloc] init];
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

typedef void  (^_BlockingTrampoline_71)(void * waiter, void * arg0, id arg1, struct CGSize arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_71 _1vvdvpi_wrapBlockingBlock_7llvxl(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_71, ^void(void * arg0, id arg1, struct CGSize arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_7llvxl* args = [[_1vvdvpi_BlockArgs_7llvxl alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_7llvxl* args = [[_1vvdvpi_BlockArgs_7llvxl alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_222)(void * sel, id arg1, struct CGSize arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_7llvxl(id target, void * sel, id arg1, struct CGSize arg2) {
  return ((_ProtocolTrampoline_222)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_5gixqa : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property long arg2;
@property (copy) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_5gixqa
@end

typedef void  (^_ListenerTrampoline_72)(void * arg0, id arg1, long arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_72 _1vvdvpi_wrapListenerBlock_5gixqa(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_72 weakSelfBlock = nil;
  _ListenerTrampoline_72 strongSelfBlock = [^void(void * arg0, id arg1, long arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_5gixqa* args = [[_1vvdvpi_BlockArgs_5gixqa alloc] init];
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

typedef void  (^_BlockingTrampoline_72)(void * waiter, void * arg0, id arg1, long arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_72 _1vvdvpi_wrapBlockingBlock_5gixqa(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_72, ^void(void * arg0, id arg1, long arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_5gixqa* args = [[_1vvdvpi_BlockArgs_5gixqa alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_5gixqa* args = [[_1vvdvpi_BlockArgs_5gixqa alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_223)(void * sel, id arg1, long arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_5gixqa(id target, void * sel, id arg1, long arg2, id arg3) {
  return ((_ProtocolTrampoline_223)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1csxhgt : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property long arg4;
@end
@implementation _1vvdvpi_BlockArgs_1csxhgt
@end

typedef void  (^_ListenerTrampoline_73)(void * arg0, id arg1, id arg2, id arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_73 _1vvdvpi_wrapListenerBlock_1csxhgt(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_73 weakSelfBlock = nil;
  _ListenerTrampoline_73 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3, long arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1csxhgt* args = [[_1vvdvpi_BlockArgs_1csxhgt alloc] init];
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

typedef void  (^_BlockingTrampoline_73)(void * waiter, void * arg0, id arg1, id arg2, id arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_73 _1vvdvpi_wrapBlockingBlock_1csxhgt(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_73, ^void(void * arg0, id arg1, id arg2, id arg3, long arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1csxhgt* args = [[_1vvdvpi_BlockArgs_1csxhgt alloc] init];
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
      _1vvdvpi_BlockArgs_1csxhgt* args = [[_1vvdvpi_BlockArgs_1csxhgt alloc] init];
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

typedef void  (^_ProtocolTrampoline_224)(void * sel, id arg1, id arg2, id arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1csxhgt(id target, void * sel, id arg1, id arg2, id arg3, long arg4) {
  return ((_ProtocolTrampoline_224)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_pu9nad : NSObject
@property (copy) id block;
@property void * arg0;
@property NSTextInputTraitType arg1;
@end
@implementation _1vvdvpi_BlockArgs_pu9nad
@end

typedef void  (^_ListenerTrampoline_74)(void * arg0, NSTextInputTraitType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_74 _1vvdvpi_wrapListenerBlock_pu9nad(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_74 weakSelfBlock = nil;
  _ListenerTrampoline_74 strongSelfBlock = [^void(void * arg0, NSTextInputTraitType arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_pu9nad* args = [[_1vvdvpi_BlockArgs_pu9nad alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_74)(void * waiter, void * arg0, NSTextInputTraitType arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_74 _1vvdvpi_wrapBlockingBlock_pu9nad(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_74, ^void(void * arg0, NSTextInputTraitType arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_pu9nad* args = [[_1vvdvpi_BlockArgs_pu9nad alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_pu9nad* args = [[_1vvdvpi_BlockArgs_pu9nad alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_225)(void * sel, NSTextInputTraitType arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_pu9nad(id target, void * sel, NSTextInputTraitType arg1) {
  return ((_ProtocolTrampoline_225)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_19w094r : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSTextStorageEditActions arg2;
@property struct _NSRange arg3;
@property long arg4;
@end
@implementation _1vvdvpi_BlockArgs_19w094r
@end

typedef void  (^_ListenerTrampoline_75)(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_75 _1vvdvpi_wrapListenerBlock_19w094r(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_75 weakSelfBlock = nil;
  _ListenerTrampoline_75 strongSelfBlock = [^void(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_19w094r* args = [[_1vvdvpi_BlockArgs_19w094r alloc] init];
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

typedef void  (^_BlockingTrampoline_75)(void * waiter, void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_75 _1vvdvpi_wrapBlockingBlock_19w094r(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_75, ^void(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_19w094r* args = [[_1vvdvpi_BlockArgs_19w094r alloc] init];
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
      _1vvdvpi_BlockArgs_19w094r* args = [[_1vvdvpi_BlockArgs_19w094r alloc] init];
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

typedef void  (^_ProtocolTrampoline_226)(void * sel, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_19w094r(id target, void * sel, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4) {
  return ((_ProtocolTrampoline_226)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1ucjyxt : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSTextStorageEditActions arg2;
@property struct _NSRange arg3;
@property long arg4;
@property struct _NSRange arg5;
@end
@implementation _1vvdvpi_BlockArgs_1ucjyxt
@end

typedef void  (^_ListenerTrampoline_76)(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_76 _1vvdvpi_wrapListenerBlock_1ucjyxt(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_76 weakSelfBlock = nil;
  _ListenerTrampoline_76 strongSelfBlock = [^void(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1ucjyxt* args = [[_1vvdvpi_BlockArgs_1ucjyxt alloc] init];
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

typedef void  (^_BlockingTrampoline_76)(void * waiter, void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_76 _1vvdvpi_wrapBlockingBlock_1ucjyxt(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_76, ^void(void * arg0, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1ucjyxt* args = [[_1vvdvpi_BlockArgs_1ucjyxt alloc] init];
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
      _1vvdvpi_BlockArgs_1ucjyxt* args = [[_1vvdvpi_BlockArgs_1ucjyxt alloc] init];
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

typedef void  (^_ProtocolTrampoline_227)(void * sel, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1ucjyxt(id target, void * sel, id arg1, NSTextStorageEditActions arg2, struct _NSRange arg3, long arg4, struct _NSRange arg5) {
  return ((_ProtocolTrampoline_227)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_jk1ljc : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (copy) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_jk1ljc
@end

typedef void  (^_ListenerTrampoline_77)(void * arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_77 _1vvdvpi_wrapListenerBlock_jk1ljc(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_77 weakSelfBlock = nil;
  _ListenerTrampoline_77 strongSelfBlock = [^void(void * arg0, id arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_jk1ljc* args = [[_1vvdvpi_BlockArgs_jk1ljc alloc] init];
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

typedef void  (^_BlockingTrampoline_77)(void * waiter, void * arg0, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_77 _1vvdvpi_wrapBlockingBlock_jk1ljc(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_77, ^void(void * arg0, id arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_jk1ljc* args = [[_1vvdvpi_BlockArgs_jk1ljc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_jk1ljc* args = [[_1vvdvpi_BlockArgs_jk1ljc alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_228)(void * sel, id arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_jk1ljc(id target, void * sel, id arg1, id arg2) {
  return ((_ProtocolTrampoline_228)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_eln3n2 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGRect arg3;
@end
@implementation _1vvdvpi_BlockArgs_eln3n2
@end

typedef void  (^_ListenerTrampoline_78)(void * arg0, id arg1, id arg2, struct CGRect arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_78 _1vvdvpi_wrapListenerBlock_eln3n2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_78 weakSelfBlock = nil;
  _ListenerTrampoline_78 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGRect arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_eln3n2* args = [[_1vvdvpi_BlockArgs_eln3n2 alloc] init];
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

typedef void  (^_BlockingTrampoline_78)(void * waiter, void * arg0, id arg1, id arg2, struct CGRect arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_78 _1vvdvpi_wrapBlockingBlock_eln3n2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_78, ^void(void * arg0, id arg1, id arg2, struct CGRect arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_eln3n2* args = [[_1vvdvpi_BlockArgs_eln3n2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_eln3n2* args = [[_1vvdvpi_BlockArgs_eln3n2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_229)(void * sel, id arg1, id arg2, struct CGRect arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_eln3n2(id target, void * sel, id arg1, id arg2, struct CGRect arg3) {
  return ((_ProtocolTrampoline_229)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_36y93g : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGRect arg3;
@property (strong) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_36y93g
@end

typedef void  (^_ListenerTrampoline_79)(void * arg0, id arg1, id arg2, struct CGRect arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_79 _1vvdvpi_wrapListenerBlock_36y93g(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_79 weakSelfBlock = nil;
  _ListenerTrampoline_79 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGRect arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_36y93g* args = [[_1vvdvpi_BlockArgs_36y93g alloc] init];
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

typedef void  (^_BlockingTrampoline_79)(void * waiter, void * arg0, id arg1, id arg2, struct CGRect arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_79 _1vvdvpi_wrapBlockingBlock_36y93g(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_79, ^void(void * arg0, id arg1, id arg2, struct CGRect arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_36y93g* args = [[_1vvdvpi_BlockArgs_36y93g alloc] init];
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
      _1vvdvpi_BlockArgs_36y93g* args = [[_1vvdvpi_BlockArgs_36y93g alloc] init];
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

typedef void  (^_ProtocolTrampoline_230)(void * sel, id arg1, id arg2, struct CGRect arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_36y93g(id target, void * sel, id arg1, id arg2, struct CGRect arg3, id arg4) {
  return ((_ProtocolTrampoline_230)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_14vjvrl : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGRect arg3;
@property (strong) id arg4;
@property unsigned long arg5;
@end
@implementation _1vvdvpi_BlockArgs_14vjvrl
@end

typedef void  (^_ListenerTrampoline_80)(void * arg0, id arg1, id arg2, struct CGRect arg3, id arg4, unsigned long arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_80 _1vvdvpi_wrapListenerBlock_14vjvrl(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_80 weakSelfBlock = nil;
  _ListenerTrampoline_80 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGRect arg3, id arg4, unsigned long arg5) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_14vjvrl* args = [[_1vvdvpi_BlockArgs_14vjvrl alloc] init];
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

typedef void  (^_BlockingTrampoline_80)(void * waiter, void * arg0, id arg1, id arg2, struct CGRect arg3, id arg4, unsigned long arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_80 _1vvdvpi_wrapBlockingBlock_14vjvrl(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_80, ^void(void * arg0, id arg1, id arg2, struct CGRect arg3, id arg4, unsigned long arg5), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_14vjvrl* args = [[_1vvdvpi_BlockArgs_14vjvrl alloc] init];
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
      _1vvdvpi_BlockArgs_14vjvrl* args = [[_1vvdvpi_BlockArgs_14vjvrl alloc] init];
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

typedef void  (^_ProtocolTrampoline_231)(void * sel, id arg1, id arg2, struct CGRect arg3, id arg4, unsigned long arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_14vjvrl(id target, void * sel, id arg1, id arg2, struct CGRect arg3, id arg4, unsigned long arg5) {
  return ((_ProtocolTrampoline_231)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_ebp9i3 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property struct CGRect arg3;
@property unsigned long arg4;
@end
@implementation _1vvdvpi_BlockArgs_ebp9i3
@end

typedef void  (^_ListenerTrampoline_81)(void * arg0, id arg1, id arg2, struct CGRect arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_81 _1vvdvpi_wrapListenerBlock_ebp9i3(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_81 weakSelfBlock = nil;
  _ListenerTrampoline_81 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, struct CGRect arg3, unsigned long arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ebp9i3* args = [[_1vvdvpi_BlockArgs_ebp9i3 alloc] init];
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

typedef void  (^_BlockingTrampoline_81)(void * waiter, void * arg0, id arg1, id arg2, struct CGRect arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_81 _1vvdvpi_wrapBlockingBlock_ebp9i3(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_81, ^void(void * arg0, id arg1, id arg2, struct CGRect arg3, unsigned long arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ebp9i3* args = [[_1vvdvpi_BlockArgs_ebp9i3 alloc] init];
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
      _1vvdvpi_BlockArgs_ebp9i3* args = [[_1vvdvpi_BlockArgs_ebp9i3 alloc] init];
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

typedef void  (^_ProtocolTrampoline_232)(void * sel, id arg1, id arg2, struct CGRect arg3, unsigned long arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_ebp9i3(id target, void * sel, id arg1, id arg2, struct CGRect arg3, unsigned long arg4) {
  return ((_ProtocolTrampoline_232)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1l9x3wg : NSObject
@property (copy) id block;
@property void * arg0;
@property unsigned long arg1;
@property struct CGPoint arg2;
@property unsigned long arg3;
@property (strong) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_1l9x3wg
@end

typedef void  (^_ListenerTrampoline_82)(void * arg0, unsigned long arg1, struct CGPoint arg2, unsigned long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_82 _1vvdvpi_wrapListenerBlock_1l9x3wg(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_82 weakSelfBlock = nil;
  _ListenerTrampoline_82 strongSelfBlock = [^void(void * arg0, unsigned long arg1, struct CGPoint arg2, unsigned long arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1l9x3wg* args = [[_1vvdvpi_BlockArgs_1l9x3wg alloc] init];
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

typedef void  (^_BlockingTrampoline_82)(void * waiter, void * arg0, unsigned long arg1, struct CGPoint arg2, unsigned long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_82 _1vvdvpi_wrapBlockingBlock_1l9x3wg(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_82, ^void(void * arg0, unsigned long arg1, struct CGPoint arg2, unsigned long arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1l9x3wg* args = [[_1vvdvpi_BlockArgs_1l9x3wg alloc] init];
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
      _1vvdvpi_BlockArgs_1l9x3wg* args = [[_1vvdvpi_BlockArgs_1l9x3wg alloc] init];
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

typedef void  (^_ProtocolTrampoline_233)(void * sel, unsigned long arg1, struct CGPoint arg2, unsigned long arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1l9x3wg(id target, void * sel, unsigned long arg1, struct CGPoint arg2, unsigned long arg3, id arg4) {
  return ((_ProtocolTrampoline_233)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_gxqm8e : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property double arg3;
@end
@implementation _1vvdvpi_BlockArgs_gxqm8e
@end

typedef void  (^_ListenerTrampoline_83)(void * arg0, id arg1, id arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_83 _1vvdvpi_wrapListenerBlock_gxqm8e(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_83 weakSelfBlock = nil;
  _ListenerTrampoline_83 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, double arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_gxqm8e* args = [[_1vvdvpi_BlockArgs_gxqm8e alloc] init];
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

typedef void  (^_BlockingTrampoline_83)(void * waiter, void * arg0, id arg1, id arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_83 _1vvdvpi_wrapBlockingBlock_gxqm8e(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_83, ^void(void * arg0, id arg1, id arg2, double arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_gxqm8e* args = [[_1vvdvpi_BlockArgs_gxqm8e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_gxqm8e* args = [[_1vvdvpi_BlockArgs_gxqm8e alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_234)(void * sel, id arg1, id arg2, double arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_gxqm8e(id target, void * sel, id arg1, id arg2, double arg3) {
  return ((_ProtocolTrampoline_234)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_ve6f9k : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property double arg2;
@end
@implementation _1vvdvpi_BlockArgs_ve6f9k
@end

typedef void  (^_ListenerTrampoline_84)(void * arg0, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_84 _1vvdvpi_wrapListenerBlock_ve6f9k(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_84 weakSelfBlock = nil;
  _ListenerTrampoline_84 strongSelfBlock = [^void(void * arg0, id arg1, double arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ve6f9k* args = [[_1vvdvpi_BlockArgs_ve6f9k alloc] init];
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

typedef void  (^_BlockingTrampoline_84)(void * waiter, void * arg0, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_84 _1vvdvpi_wrapBlockingBlock_ve6f9k(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_84, ^void(void * arg0, id arg1, double arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ve6f9k* args = [[_1vvdvpi_BlockArgs_ve6f9k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_ve6f9k* args = [[_1vvdvpi_BlockArgs_ve6f9k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_235)(void * sel, id arg1, double arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_ve6f9k(id target, void * sel, id arg1, double arg2) {
  return ((_ProtocolTrampoline_235)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_lm7h8j : NSObject
@property (copy) id block;
@property void * arg0;
@property NSWritingToolsBehavior arg1;
@end
@implementation _1vvdvpi_BlockArgs_lm7h8j
@end

typedef void  (^_ListenerTrampoline_85)(void * arg0, NSWritingToolsBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_85 _1vvdvpi_wrapListenerBlock_lm7h8j(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_85 weakSelfBlock = nil;
  _ListenerTrampoline_85 strongSelfBlock = [^void(void * arg0, NSWritingToolsBehavior arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_lm7h8j* args = [[_1vvdvpi_BlockArgs_lm7h8j alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_85)(void * waiter, void * arg0, NSWritingToolsBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_85 _1vvdvpi_wrapBlockingBlock_lm7h8j(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_85, ^void(void * arg0, NSWritingToolsBehavior arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_lm7h8j* args = [[_1vvdvpi_BlockArgs_lm7h8j alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_lm7h8j* args = [[_1vvdvpi_BlockArgs_lm7h8j alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_236)(void * sel, NSWritingToolsBehavior arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_lm7h8j(id target, void * sel, NSWritingToolsBehavior arg1) {
  return ((_ProtocolTrampoline_236)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_xx612k : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property (strong) id arg2;
@property (strong) id arg3;
@property (copy) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_xx612k
@end

typedef void  (^_ListenerTrampoline_86)(void * arg0, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_86 _1vvdvpi_wrapListenerBlock_xx612k(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_86 weakSelfBlock = nil;
  _ListenerTrampoline_86 strongSelfBlock = [^void(void * arg0, id arg1, id arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_xx612k* args = [[_1vvdvpi_BlockArgs_xx612k alloc] init];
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

typedef void  (^_BlockingTrampoline_86)(void * waiter, void * arg0, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_86 _1vvdvpi_wrapBlockingBlock_xx612k(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_86, ^void(void * arg0, id arg1, id arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_xx612k* args = [[_1vvdvpi_BlockArgs_xx612k alloc] init];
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
      _1vvdvpi_BlockArgs_xx612k* args = [[_1vvdvpi_BlockArgs_xx612k alloc] init];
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

typedef void  (^_ProtocolTrampoline_237)(void * sel, id arg1, id arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_xx612k(id target, void * sel, id arg1, id arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_237)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1jo11bz : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGPoint arg2;
@property (copy) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_1jo11bz
@end

typedef void  (^_ListenerTrampoline_87)(void * arg0, id arg1, struct CGPoint arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_87 _1vvdvpi_wrapListenerBlock_1jo11bz(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_87 weakSelfBlock = nil;
  _ListenerTrampoline_87 strongSelfBlock = [^void(void * arg0, id arg1, struct CGPoint arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1jo11bz* args = [[_1vvdvpi_BlockArgs_1jo11bz alloc] init];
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

typedef void  (^_BlockingTrampoline_87)(void * waiter, void * arg0, id arg1, struct CGPoint arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_87 _1vvdvpi_wrapBlockingBlock_1jo11bz(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_87, ^void(void * arg0, id arg1, struct CGPoint arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1jo11bz* args = [[_1vvdvpi_BlockArgs_1jo11bz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1jo11bz* args = [[_1vvdvpi_BlockArgs_1jo11bz alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_238)(void * sel, id arg1, struct CGPoint arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1jo11bz(id target, void * sel, id arg1, struct CGPoint arg2, id arg3) {
  return ((_ProtocolTrampoline_238)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1n5mqz5 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct _NSRange arg2;
@property (strong) id arg3;
@property (strong) id arg4;
@property NSWritingToolsCoordinatorTextReplacementReason arg5;
@property (strong) id arg6;
@property (copy) id arg7;
@end
@implementation _1vvdvpi_BlockArgs_1n5mqz5
@end

typedef void  (^_ListenerTrampoline_88)(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4, NSWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_88 _1vvdvpi_wrapListenerBlock_1n5mqz5(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_88 weakSelfBlock = nil;
  _ListenerTrampoline_88 strongSelfBlock = [^void(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4, NSWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1n5mqz5* args = [[_1vvdvpi_BlockArgs_1n5mqz5 alloc] init];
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

typedef void  (^_BlockingTrampoline_88)(void * waiter, void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4, NSWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_88 _1vvdvpi_wrapBlockingBlock_1n5mqz5(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_88, ^void(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4, NSWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1n5mqz5* args = [[_1vvdvpi_BlockArgs_1n5mqz5 alloc] init];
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
      _1vvdvpi_BlockArgs_1n5mqz5* args = [[_1vvdvpi_BlockArgs_1n5mqz5 alloc] init];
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

typedef void  (^_ProtocolTrampoline_239)(void * sel, id arg1, struct _NSRange arg2, id arg3, id arg4, NSWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1n5mqz5(id target, void * sel, id arg1, struct _NSRange arg2, id arg3, id arg4, NSWritingToolsCoordinatorTextReplacementReason arg5, id arg6, id arg7) {
  return ((_ProtocolTrampoline_239)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6, arg7);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1oetkgs : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct _NSRange arg2;
@property (strong) id arg3;
@property (copy) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_1oetkgs
@end

typedef void  (^_ListenerTrampoline_89)(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_89 _1vvdvpi_wrapListenerBlock_1oetkgs(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_89 weakSelfBlock = nil;
  _ListenerTrampoline_89 strongSelfBlock = [^void(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1oetkgs* args = [[_1vvdvpi_BlockArgs_1oetkgs alloc] init];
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

typedef void  (^_BlockingTrampoline_89)(void * waiter, void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_89 _1vvdvpi_wrapBlockingBlock_1oetkgs(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_89, ^void(void * arg0, id arg1, struct _NSRange arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1oetkgs* args = [[_1vvdvpi_BlockArgs_1oetkgs alloc] init];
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
      _1vvdvpi_BlockArgs_1oetkgs* args = [[_1vvdvpi_BlockArgs_1oetkgs alloc] init];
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

typedef void  (^_ProtocolTrampoline_240)(void * sel, id arg1, struct _NSRange arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1oetkgs(id target, void * sel, id arg1, struct _NSRange arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_240)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1q5vgwd : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct CGRect arg2;
@property (strong) id arg3;
@property (copy) id arg4;
@end
@implementation _1vvdvpi_BlockArgs_1q5vgwd
@end

typedef void  (^_ListenerTrampoline_90)(void * arg0, id arg1, struct CGRect arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_90 _1vvdvpi_wrapListenerBlock_1q5vgwd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_90 weakSelfBlock = nil;
  _ListenerTrampoline_90 strongSelfBlock = [^void(void * arg0, id arg1, struct CGRect arg2, id arg3, id arg4) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1q5vgwd* args = [[_1vvdvpi_BlockArgs_1q5vgwd alloc] init];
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

typedef void  (^_BlockingTrampoline_90)(void * waiter, void * arg0, id arg1, struct CGRect arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_90 _1vvdvpi_wrapBlockingBlock_1q5vgwd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_90, ^void(void * arg0, id arg1, struct CGRect arg2, id arg3, id arg4), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1q5vgwd* args = [[_1vvdvpi_BlockArgs_1q5vgwd alloc] init];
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
      _1vvdvpi_BlockArgs_1q5vgwd* args = [[_1vvdvpi_BlockArgs_1q5vgwd alloc] init];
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

typedef void  (^_ProtocolTrampoline_241)(void * sel, id arg1, struct CGRect arg2, id arg3, id arg4);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1q5vgwd(id target, void * sel, id arg1, struct CGRect arg2, id arg3, id arg4) {
  return ((_ProtocolTrampoline_241)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_kqrjsn : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSWritingToolsCoordinatorContextScope arg2;
@property (copy) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_kqrjsn
@end

typedef void  (^_ListenerTrampoline_91)(void * arg0, id arg1, NSWritingToolsCoordinatorContextScope arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_91 _1vvdvpi_wrapListenerBlock_kqrjsn(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_91 weakSelfBlock = nil;
  _ListenerTrampoline_91 strongSelfBlock = [^void(void * arg0, id arg1, NSWritingToolsCoordinatorContextScope arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_kqrjsn* args = [[_1vvdvpi_BlockArgs_kqrjsn alloc] init];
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

typedef void  (^_BlockingTrampoline_91)(void * waiter, void * arg0, id arg1, NSWritingToolsCoordinatorContextScope arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_91 _1vvdvpi_wrapBlockingBlock_kqrjsn(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_91, ^void(void * arg0, id arg1, NSWritingToolsCoordinatorContextScope arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_kqrjsn* args = [[_1vvdvpi_BlockArgs_kqrjsn alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_kqrjsn* args = [[_1vvdvpi_BlockArgs_kqrjsn alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_242)(void * sel, id arg1, NSWritingToolsCoordinatorContextScope arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_kqrjsn(id target, void * sel, id arg1, NSWritingToolsCoordinatorContextScope arg2, id arg3) {
  return ((_ProtocolTrampoline_242)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_15rjqcd : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSWritingToolsCoordinatorState arg2;
@property (copy) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_15rjqcd
@end

typedef void  (^_ListenerTrampoline_92)(void * arg0, id arg1, NSWritingToolsCoordinatorState arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_92 _1vvdvpi_wrapListenerBlock_15rjqcd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_92 weakSelfBlock = nil;
  _ListenerTrampoline_92 strongSelfBlock = [^void(void * arg0, id arg1, NSWritingToolsCoordinatorState arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_15rjqcd* args = [[_1vvdvpi_BlockArgs_15rjqcd alloc] init];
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

typedef void  (^_BlockingTrampoline_92)(void * waiter, void * arg0, id arg1, NSWritingToolsCoordinatorState arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_92 _1vvdvpi_wrapBlockingBlock_15rjqcd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_92, ^void(void * arg0, id arg1, NSWritingToolsCoordinatorState arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_15rjqcd* args = [[_1vvdvpi_BlockArgs_15rjqcd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_15rjqcd* args = [[_1vvdvpi_BlockArgs_15rjqcd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_243)(void * sel, id arg1, NSWritingToolsCoordinatorState arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_15rjqcd(id target, void * sel, id arg1, NSWritingToolsCoordinatorState arg2, id arg3) {
  return ((_ProtocolTrampoline_243)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1ciiwew : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSWritingToolsCoordinatorTextAnimation arg2;
@property struct _NSRange arg3;
@property (strong) id arg4;
@property NSWritingToolsCoordinatorTextDecoration arg5;
@property (copy) id arg6;
@end
@implementation _1vvdvpi_BlockArgs_1ciiwew
@end

typedef void  (^_ListenerTrampoline_93)(void * arg0, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, NSWritingToolsCoordinatorTextDecoration arg5, id arg6);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_93 _1vvdvpi_wrapListenerBlock_1ciiwew(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_93 weakSelfBlock = nil;
  _ListenerTrampoline_93 strongSelfBlock = [^void(void * arg0, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, NSWritingToolsCoordinatorTextDecoration arg5, id arg6) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1ciiwew* args = [[_1vvdvpi_BlockArgs_1ciiwew alloc] init];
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

typedef void  (^_BlockingTrampoline_93)(void * waiter, void * arg0, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, NSWritingToolsCoordinatorTextDecoration arg5, id arg6);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_93 _1vvdvpi_wrapBlockingBlock_1ciiwew(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_93, ^void(void * arg0, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, NSWritingToolsCoordinatorTextDecoration arg5, id arg6), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1ciiwew* args = [[_1vvdvpi_BlockArgs_1ciiwew alloc] init];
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
      _1vvdvpi_BlockArgs_1ciiwew* args = [[_1vvdvpi_BlockArgs_1ciiwew alloc] init];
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

typedef void  (^_ProtocolTrampoline_244)(void * sel, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, NSWritingToolsCoordinatorTextDecoration arg5, id arg6);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1ciiwew(id target, void * sel, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, NSWritingToolsCoordinatorTextDecoration arg5, id arg6) {
  return ((_ProtocolTrampoline_244)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5, arg6);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_iclubh : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSWritingToolsCoordinatorTextAnimation arg2;
@property struct _NSRange arg3;
@property (strong) id arg4;
@property (copy) id arg5;
@end
@implementation _1vvdvpi_BlockArgs_iclubh
@end

typedef void  (^_ListenerTrampoline_94)(void * arg0, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_94 _1vvdvpi_wrapListenerBlock_iclubh(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_94 weakSelfBlock = nil;
  _ListenerTrampoline_94 strongSelfBlock = [^void(void * arg0, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_iclubh* args = [[_1vvdvpi_BlockArgs_iclubh alloc] init];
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

typedef void  (^_BlockingTrampoline_94)(void * waiter, void * arg0, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_94 _1vvdvpi_wrapBlockingBlock_iclubh(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_94, ^void(void * arg0, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_iclubh* args = [[_1vvdvpi_BlockArgs_iclubh alloc] init];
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
      _1vvdvpi_BlockArgs_iclubh* args = [[_1vvdvpi_BlockArgs_iclubh alloc] init];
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

typedef void  (^_ProtocolTrampoline_245)(void * sel, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_iclubh(id target, void * sel, id arg1, NSWritingToolsCoordinatorTextAnimation arg2, struct _NSRange arg3, id arg4, id arg5) {
  return ((_ProtocolTrampoline_245)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4, arg5);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_8seuo : NSObject
@property (copy) id block;
@property void * arg0;
@property NSWritingToolsResultOptions arg1;
@end
@implementation _1vvdvpi_BlockArgs_8seuo
@end

typedef void  (^_ListenerTrampoline_95)(void * arg0, NSWritingToolsResultOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_95 _1vvdvpi_wrapListenerBlock_8seuo(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_95 weakSelfBlock = nil;
  _ListenerTrampoline_95 strongSelfBlock = [^void(void * arg0, NSWritingToolsResultOptions arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_8seuo* args = [[_1vvdvpi_BlockArgs_8seuo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_95)(void * waiter, void * arg0, NSWritingToolsResultOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_95 _1vvdvpi_wrapBlockingBlock_8seuo(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_95, ^void(void * arg0, NSWritingToolsResultOptions arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_8seuo* args = [[_1vvdvpi_BlockArgs_8seuo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_8seuo* args = [[_1vvdvpi_BlockArgs_8seuo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_246)(void * sel, NSWritingToolsResultOptions arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_8seuo(id target, void * sel, NSWritingToolsResultOptions arg1) {
  return ((_ProtocolTrampoline_246)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_10lndml : NSObject
@property (copy) id block;
@property void * arg0;
@property BOOL arg1;
@end
@implementation _1vvdvpi_BlockArgs_10lndml
@end

typedef void  (^_ListenerTrampoline_96)(void * arg0, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_96 _1vvdvpi_wrapListenerBlock_10lndml(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_96 weakSelfBlock = nil;
  _ListenerTrampoline_96 strongSelfBlock = [^void(void * arg0, BOOL arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_10lndml* args = [[_1vvdvpi_BlockArgs_10lndml alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_96)(void * waiter, void * arg0, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_96 _1vvdvpi_wrapBlockingBlock_10lndml(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_96, ^void(void * arg0, BOOL arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_10lndml* args = [[_1vvdvpi_BlockArgs_10lndml alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_10lndml* args = [[_1vvdvpi_BlockArgs_10lndml alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_247)(void * sel, BOOL arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_10lndml(id target, void * sel, BOOL arg1) {
  return ((_ProtocolTrampoline_247)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1lgh494 : NSObject
@property (copy) id block;
@property void * arg0;
@property BOOL arg1;
@property struct CGRect arg2;
@property (strong) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_1lgh494
@end

typedef void  (^_ListenerTrampoline_97)(void * arg0, BOOL arg1, struct CGRect arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_97 _1vvdvpi_wrapListenerBlock_1lgh494(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_97 weakSelfBlock = nil;
  _ListenerTrampoline_97 strongSelfBlock = [^void(void * arg0, BOOL arg1, struct CGRect arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1lgh494* args = [[_1vvdvpi_BlockArgs_1lgh494 alloc] init];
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

typedef void  (^_BlockingTrampoline_97)(void * waiter, void * arg0, BOOL arg1, struct CGRect arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_97 _1vvdvpi_wrapBlockingBlock_1lgh494(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_97, ^void(void * arg0, BOOL arg1, struct CGRect arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1lgh494* args = [[_1vvdvpi_BlockArgs_1lgh494 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1lgh494* args = [[_1vvdvpi_BlockArgs_1lgh494 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_248)(void * sel, BOOL arg1, struct CGRect arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1lgh494(id target, void * sel, BOOL arg1, struct CGRect arg2, id arg3) {
  return ((_ProtocolTrampoline_248)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_j7ve0z : NSObject
@property (copy) id block;
@property void * arg0;
@property BOOL arg1;
@property (strong) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_j7ve0z
@end

typedef void  (^_ListenerTrampoline_98)(void * arg0, BOOL arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_98 _1vvdvpi_wrapListenerBlock_j7ve0z(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_98 weakSelfBlock = nil;
  _ListenerTrampoline_98 strongSelfBlock = [^void(void * arg0, BOOL arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_j7ve0z* args = [[_1vvdvpi_BlockArgs_j7ve0z alloc] init];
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

typedef void  (^_BlockingTrampoline_98)(void * waiter, void * arg0, BOOL arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_98 _1vvdvpi_wrapBlockingBlock_j7ve0z(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_98, ^void(void * arg0, BOOL arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_j7ve0z* args = [[_1vvdvpi_BlockArgs_j7ve0z alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_j7ve0z* args = [[_1vvdvpi_BlockArgs_j7ve0z alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_249)(void * sel, BOOL arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_j7ve0z(id target, void * sel, BOOL arg1, id arg2) {
  return ((_ProtocolTrampoline_249)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_18sfmo2 : NSObject
@property (copy) id block;
@property void * arg0;
@property double arg1;
@end
@implementation _1vvdvpi_BlockArgs_18sfmo2
@end

typedef void  (^_ListenerTrampoline_99)(void * arg0, double arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_99 _1vvdvpi_wrapListenerBlock_18sfmo2(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_99 weakSelfBlock = nil;
  _ListenerTrampoline_99 strongSelfBlock = [^void(void * arg0, double arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18sfmo2* args = [[_1vvdvpi_BlockArgs_18sfmo2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_99)(void * waiter, void * arg0, double arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_99 _1vvdvpi_wrapBlockingBlock_18sfmo2(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_99, ^void(void * arg0, double arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18sfmo2* args = [[_1vvdvpi_BlockArgs_18sfmo2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18sfmo2* args = [[_1vvdvpi_BlockArgs_18sfmo2 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_250)(void * sel, double arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_18sfmo2(id target, void * sel, double arg1) {
  return ((_ProtocolTrampoline_250)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1fcaigd : NSObject
@property (copy) id block;
@property void * arg0;
@property float arg1;
@end
@implementation _1vvdvpi_BlockArgs_1fcaigd
@end

typedef void  (^_ListenerTrampoline_100)(void * arg0, float arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_100 _1vvdvpi_wrapListenerBlock_1fcaigd(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_100 weakSelfBlock = nil;
  _ListenerTrampoline_100 strongSelfBlock = [^void(void * arg0, float arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1fcaigd* args = [[_1vvdvpi_BlockArgs_1fcaigd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_100)(void * waiter, void * arg0, float arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_100 _1vvdvpi_wrapBlockingBlock_1fcaigd(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_100, ^void(void * arg0, float arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1fcaigd* args = [[_1vvdvpi_BlockArgs_1fcaigd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1fcaigd* args = [[_1vvdvpi_BlockArgs_1fcaigd alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_251)(void * sel, float arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1fcaigd(id target, void * sel, float arg1) {
  return ((_ProtocolTrampoline_251)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1l4hxwm : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@end
@implementation _1vvdvpi_BlockArgs_1l4hxwm
@end

typedef void  (^_ListenerTrampoline_101)(void * arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_101 _1vvdvpi_wrapListenerBlock_1l4hxwm(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_101 weakSelfBlock = nil;
  _ListenerTrampoline_101 strongSelfBlock = [^void(void * arg0, id arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1l4hxwm* args = [[_1vvdvpi_BlockArgs_1l4hxwm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_101)(void * waiter, void * arg0, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_101 _1vvdvpi_wrapBlockingBlock_1l4hxwm(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_101, ^void(void * arg0, id arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1l4hxwm* args = [[_1vvdvpi_BlockArgs_1l4hxwm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1l4hxwm* args = [[_1vvdvpi_BlockArgs_1l4hxwm alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_252)(void * sel, id arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1l4hxwm(id target, void * sel, id arg1) {
  return ((_ProtocolTrampoline_252)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_7dzmi7 : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property NSStringEnumerationOptions arg2;
@property (copy) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_7dzmi7
@end

typedef void  (^_ListenerTrampoline_102)(void * arg0, id arg1, NSStringEnumerationOptions arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_102 _1vvdvpi_wrapListenerBlock_7dzmi7(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_102 weakSelfBlock = nil;
  _ListenerTrampoline_102 strongSelfBlock = [^void(void * arg0, id arg1, NSStringEnumerationOptions arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_7dzmi7* args = [[_1vvdvpi_BlockArgs_7dzmi7 alloc] init];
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

typedef void  (^_BlockingTrampoline_102)(void * waiter, void * arg0, id arg1, NSStringEnumerationOptions arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_102 _1vvdvpi_wrapBlockingBlock_7dzmi7(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_102, ^void(void * arg0, id arg1, NSStringEnumerationOptions arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_7dzmi7* args = [[_1vvdvpi_BlockArgs_7dzmi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_7dzmi7* args = [[_1vvdvpi_BlockArgs_7dzmi7 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_253)(void * sel, id arg1, NSStringEnumerationOptions arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_7dzmi7(id target, void * sel, id arg1, NSStringEnumerationOptions arg2, id arg3) {
  return ((_ProtocolTrampoline_253)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_18jmq2k : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property BOOL arg2;
@property (copy) id arg3;
@end
@implementation _1vvdvpi_BlockArgs_18jmq2k
@end

typedef void  (^_ListenerTrampoline_103)(void * arg0, id arg1, BOOL arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_103 _1vvdvpi_wrapListenerBlock_18jmq2k(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_103 weakSelfBlock = nil;
  _ListenerTrampoline_103 strongSelfBlock = [^void(void * arg0, id arg1, BOOL arg2, id arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18jmq2k* args = [[_1vvdvpi_BlockArgs_18jmq2k alloc] init];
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

typedef void  (^_BlockingTrampoline_103)(void * waiter, void * arg0, id arg1, BOOL arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_103 _1vvdvpi_wrapBlockingBlock_18jmq2k(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_103, ^void(void * arg0, id arg1, BOOL arg2, id arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18jmq2k* args = [[_1vvdvpi_BlockArgs_18jmq2k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_18jmq2k* args = [[_1vvdvpi_BlockArgs_18jmq2k alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_254)(void * sel, id arg1, BOOL arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_18jmq2k(id target, void * sel, id arg1, BOOL arg2, id arg3) {
  return ((_ProtocolTrampoline_254)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_drgxon : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct _NSRange arg2;
@property struct _NSRange arg3;
@end
@implementation _1vvdvpi_BlockArgs_drgxon
@end

typedef void  (^_ListenerTrampoline_104)(void * arg0, id arg1, struct _NSRange arg2, struct _NSRange arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_104 _1vvdvpi_wrapListenerBlock_drgxon(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_104 weakSelfBlock = nil;
  _ListenerTrampoline_104 strongSelfBlock = [^void(void * arg0, id arg1, struct _NSRange arg2, struct _NSRange arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_drgxon* args = [[_1vvdvpi_BlockArgs_drgxon alloc] init];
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

typedef void  (^_BlockingTrampoline_104)(void * waiter, void * arg0, id arg1, struct _NSRange arg2, struct _NSRange arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_104 _1vvdvpi_wrapBlockingBlock_drgxon(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_104, ^void(void * arg0, id arg1, struct _NSRange arg2, struct _NSRange arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_drgxon* args = [[_1vvdvpi_BlockArgs_drgxon alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_drgxon* args = [[_1vvdvpi_BlockArgs_drgxon alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_255)(void * sel, id arg1, struct _NSRange arg2, struct _NSRange arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_drgxon(id target, void * sel, id arg1, struct _NSRange arg2, struct _NSRange arg3) {
  return ((_ProtocolTrampoline_255)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_1teny3c : NSObject
@property (copy) id block;
@property void * arg0;
@property (strong) id arg1;
@property struct objc_selector * arg2;
@property void * arg3;
@end
@implementation _1vvdvpi_BlockArgs_1teny3c
@end

typedef void  (^_ListenerTrampoline_105)(void * arg0, id arg1, struct objc_selector * arg2, void * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_105 _1vvdvpi_wrapListenerBlock_1teny3c(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_105 weakSelfBlock = nil;
  _ListenerTrampoline_105 strongSelfBlock = [^void(void * arg0, id arg1, struct objc_selector * arg2, void * arg3) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1teny3c* args = [[_1vvdvpi_BlockArgs_1teny3c alloc] init];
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

typedef void  (^_BlockingTrampoline_105)(void * waiter, void * arg0, id arg1, struct objc_selector * arg2, void * arg3);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_105 _1vvdvpi_wrapBlockingBlock_1teny3c(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_105, ^void(void * arg0, id arg1, struct objc_selector * arg2, void * arg3), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1teny3c* args = [[_1vvdvpi_BlockArgs_1teny3c alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_1teny3c* args = [[_1vvdvpi_BlockArgs_1teny3c alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      args.arg3 = arg3;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_256)(void * sel, id arg1, struct objc_selector * arg2, void * arg3);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_1teny3c(id target, void * sel, id arg1, struct objc_selector * arg2, void * arg3) {
  return ((_ProtocolTrampoline_256)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_be1lg6 : NSObject
@property (copy) id block;
@property void * arg0;
@property struct objc_selector * arg1;
@end
@implementation _1vvdvpi_BlockArgs_be1lg6
@end

typedef void  (^_ListenerTrampoline_106)(void * arg0, struct objc_selector * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_106 _1vvdvpi_wrapListenerBlock_be1lg6(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_106 weakSelfBlock = nil;
  _ListenerTrampoline_106 strongSelfBlock = [^void(void * arg0, struct objc_selector * arg1) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_be1lg6* args = [[_1vvdvpi_BlockArgs_be1lg6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeListenerPortBlock(port, (__bridge_retained void*)args);
    }
  } copy];
  weakSelfBlock = strongSelfBlock;
  return strongSelfBlock;
}

typedef void  (^_BlockingTrampoline_106)(void * waiter, void * arg0, struct objc_selector * arg1);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_106 _1vvdvpi_wrapBlockingBlock_be1lg6(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_106, ^void(void * arg0, struct objc_selector * arg1), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_be1lg6* args = [[_1vvdvpi_BlockArgs_be1lg6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_be1lg6* args = [[_1vvdvpi_BlockArgs_be1lg6 alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_257)(void * sel, struct objc_selector * arg1);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_be1lg6(id target, void * sel, struct objc_selector * arg1) {
  return ((_ProtocolTrampoline_257)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1);
}

__attribute__((visibility("default")))
@interface _1vvdvpi_BlockArgs_dpfojo : NSObject
@property (copy) id block;
@property void * arg0;
@property struct objc_selector * arg1;
@property (strong) id arg2;
@end
@implementation _1vvdvpi_BlockArgs_dpfojo
@end

typedef void  (^_ListenerTrampoline_107)(void * arg0, struct objc_selector * arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_107 _1vvdvpi_wrapListenerBlock_dpfojo(
    int64_t port, DOBJC_Context* ctx) NS_RETURNS_RETAINED {
  __block __weak _ListenerTrampoline_107 weakSelfBlock = nil;
  _ListenerTrampoline_107 strongSelfBlock = [^void(void * arg0, struct objc_selector * arg1, id arg2) {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_dpfojo* args = [[_1vvdvpi_BlockArgs_dpfojo alloc] init];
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

typedef void  (^_BlockingTrampoline_107)(void * waiter, void * arg0, struct objc_selector * arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
_ListenerTrampoline_107 _1vvdvpi_wrapBlockingBlock_dpfojo(int64_t port, DOBJC_Context* ctx,
    void (*directInvoke)(void*)) NS_RETURNS_RETAINED {
  BLOCKING_BLOCK_IMPL(ctx, _ListenerTrampoline_107, ^void(void * arg0, struct objc_selector * arg1, id arg2), {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_dpfojo* args = [[_1vvdvpi_BlockArgs_dpfojo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      directInvoke((__bridge_retained void*)args);
    }
  }, {
    @autoreleasepool {
      _1vvdvpi_BlockArgs_dpfojo* args = [[_1vvdvpi_BlockArgs_dpfojo alloc] init];
      args.block = weakSelfBlock;
      args.arg0 = arg0;
      args.arg1 = arg1;
      args.arg2 = arg2;
      ctx->invokeBlockingPortBlock(port, (__bridge_retained void*)args, waiter);
    }
  });
}

typedef void  (^_ProtocolTrampoline_258)(void * sel, struct objc_selector * arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
void  _1vvdvpi_protocolTrampoline_dpfojo(id target, void * sel, struct objc_selector * arg1, id arg2) {
  return ((_ProtocolTrampoline_258)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_259)(void * sel, id arg1, unsigned long arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_skjqxk(id target, void * sel, id arg1, unsigned long arg2) {
  return ((_ProtocolTrampoline_259)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_260)(void * sel, id arg1, struct CGPoint arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_uah4a0(id target, void * sel, id arg1, struct CGPoint arg2) {
  return ((_ProtocolTrampoline_260)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_261)(void * sel, id arg1, NSTextContentManagerEnumerationOptions arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1dxsa0d(id target, void * sel, id arg1, NSTextContentManagerEnumerationOptions arg2, id arg3) {
  return ((_ProtocolTrampoline_261)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_262)(void * sel, unsigned long arg1, id arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_sov0i8(id target, void * sel, unsigned long arg1, id arg2) {
  return ((_ProtocolTrampoline_262)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_263)(void * sel, id arg1, long arg2, id arg3);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_1dewx97(id target, void * sel, id arg1, long arg2, id arg3) {
  return ((_ProtocolTrampoline_263)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3);
}

typedef id  (^_ProtocolTrampoline_264)(void * sel, long arg1, long arg2);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_wrzr3t(id target, void * sel, long arg1, long arg2) {
  return ((_ProtocolTrampoline_264)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2);
}

typedef id  (^_ProtocolTrampoline_265)(void * sel, id arg1, long arg2, id arg3, NSRuleEditorRowType arg4);
__attribute__((visibility("default"))) __attribute__((used))
id  _1vvdvpi_protocolTrampoline_meja6l(id target, void * sel, id arg1, long arg2, id arg3, NSRuleEditorRowType arg4) {
  return ((_ProtocolTrampoline_265)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel, arg1, arg2, arg3, arg4);
}

typedef struct objc_selector *  (^_ProtocolTrampoline_266)(void * sel);
__attribute__((visibility("default"))) __attribute__((used))
struct objc_selector *  _1vvdvpi_protocolTrampoline_ixproo(id target, void * sel) {
  return ((_ProtocolTrampoline_266)((id (*)(id, SEL, SEL))objc_msgSend)(target, @selector(getDOBJCDartProtocolMethodForSelector:), sel))(sel);
}
#undef BLOCKING_BLOCK_IMPL

#pragma clang diagnostic pop

# native_ui_yoga

A Yoga layout adapter for the retained tree in [native_ui_core](../native_ui_core).
The [native_ui](../native_ui) facade already selects it for AppKit, UIKit
and the DOM. To use it with a custom platform, supply the engine explicitly.

```dart
import 'package:native_ui_yoga/native_ui_yoga.dart';

Future<NativeElement> createRoot(NativePlatform platform) async {
  await Yoga.initialize();
  return NativeElement.root(platform: platform, engine: const YogaLayoutEngine());
}
```

Set shared properties on `element.style`. The `element.style.yoga` accessor
exposes additional Yoga-specific styles. Add and dispose children through the
element tree. Call `root.layout(width: w, height: h)` when the viewport changes.
Layout applies parent-relative frames synchronously. A clean tree reuses its
layout at the same viewport size. Text edits update the view immediately.
If Yoga has never needed the leaf’s intrinsic size and the root is clean,
the edit skips layout. A later change to content sizing measures the latest text.

## Intrinsic text edits

A fixed-height row stretched through regular columns can size its only
unstyled label or button independently. The adapter measures the new text,
caps its width at the row width and updates the native frame synchronously.
The next resize or style change uses the latest text when Yoga runs again.
The adapter falls back to full layout for siblings in the row, fractional
widths, custom alignment, wrapping, pending style changes or exposed Yoga
handles. The same rules apply to native and DOM hosts.

## Width changes

For a clean stack of stretched columns with fixed-height leaves, the adapter
can reuse Yoga's positions and heights. It changes each frame's width by the
viewport delta, including during continuous drags. Fixed gaps and whole-point
padding and margins are supported. Fractional viewport widths, changes in
height, or widths that might clip the insets use a full Yoga pass.

Reading `element.frame` returns the current geometry. Accessing
`element.style.yoga` synchronizes the underlying Yoga tree and opts the tree
out of width reuse because the handle can be mutated later. Styles such as
percentage sizes, wrapping, and non-stretch alignment also select full layout.

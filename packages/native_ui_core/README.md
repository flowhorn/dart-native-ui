# native_ui_core

Implement [NativePlatform and NativeView](lib/native_ui_core.dart) to supply
containers, single-line labels and buttons to a layout engine. Coordinates
are parent-relative points from the top left. The caller owns each view.
[ApplePlatform](lib/apple.dart) manages retained handles and callback lifetimes
for the AppKit and UIKit packages. This package has no build hook.

## Shared tree and layout

Import [tree.dart](lib/tree.dart) for `NativeElement`, `ControlElement`,
`NavigationStack`, and the [layout contracts](lib/src/layout.dart). The
library can be used without Flutter, Apple frameworks, a browser or Yoga.

A host supplies a platform and a `LayoutEngine` to `NativeElement.root`.
Each element owns a view and a layout node. Builders set `LayoutStyle`
properties. The engine manages node attachment, measurement, layout,
frame reporting and disposal. A rebuilt tree keeps its original engine.

# native_ui_core

Implement [NativePlatform and NativeView](lib/native_ui_core.dart) to supply
containers, single-line labels and buttons to a layout engine. Coordinates
are parent-relative points from the top left. The caller owns each view.
[ApplePlatform](lib/apple.dart) manages retained handles and callback lifetimes
for the AppKit and UIKit packages. This package has no build hook.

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

## Responsive builders

Call `element.layoutBuilder((context, constraints) { ... })` once during
construction. A builder can update the container's internal layout and the
styles of its descendants. Use `constraints.maxWidth` and
`constraints.maxHeight` in logical points. The root sees the host viewport
before scrolling. Set `context.minHeight` on each pass if the page should
scroll vertically in a smaller Flutter or browser viewport.

Create controls once in the main tree builder, or use
`context.container(key: 'panel', build: ...)` to initialize a child lazily.
The context retains each child by key. Give siblings distinct keys. Use
`style.display` to hide a retained child. Repeated calls to ordinary
`element.container()` would append new children on each pass.

A nested builder should depend on space supplied by its parent. Flutter
passes local box constraints, which can be unbounded on a flex axis.
Yoga uses the local computed box and resolves nested changes before
applying frames. Keep the size used for a breakpoint independent of the
choice it controls. Avoid calling `layout` or `relayout` inside a builder.
An engine can implement `LayoutBuilderNode` to support this API.

# native_ui_flutter

Mount a shared `native_ui` builder in a Flutter app. The host owns the
retained Dart tree, builds a Flutter widget hierarchy and dispatches
edits to the builder's callbacks. The package imports Flutter's widgets
layer. The application or a separate design-system package supplies
the renderer.

[Generate a standalone Flutter app](../../templates#flutter) with either renderer, a web runner and a widget test.

## Choose a renderer

The host has no design-system dependency. Install just the renderer you need
alongside this package, or use both in a single app.

| Package | Renderer | Example shell |
| --- | --- | --- |
| [native_ui_flutter_material](../native_ui_flutter_material) | `const MaterialRenderer()` | `MaterialApp` and `Scaffold` |
| [native_ui_flutter_cupertino](../native_ui_flutter_cupertino) | `const CupertinoRenderer()` | `CupertinoApp` and `CupertinoPageScaffold` |

Each package includes a standalone app snippet. Both renderers work with
the same `NativeUiHost`. Pass a different renderer to the existing host with
a stable builder to remeasure without replacing the tree. The shared editor
retains its controller and selection when switching field widgets.

## Embed a builder

```dart
import 'package:flutter/widgets.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;

Widget settings(ui.FlutterRenderer renderer) =>
    ui.NativeUiHost(renderer: renderer, build: buildSettings);

void buildSettings(ui.NativeElement root) {
  root.style.gap = 16;
  final label = root.label('Notifications');
  final toggle = root.control(
    ui.Toggle(onChanged: (v) => label.text = v ? 'Enabled' : 'Disabled'),
    key: 'notifications',
  );
  label.text = toggle.value ? 'Enabled' : 'Disabled';
}
```

Place the host in a bounded region such as an `Expanded` or `SizedBox`.
It follows its constraints and scrolls a taller tree when the root
responsive builder sets `context.minHeight`. Keep a stable named builder. Flutter hot reload and builder replacement rebuild the tree
and restore edited values with compatible keys. Keep other state outside
the builder. Widget-local state such as focus can reset during a rebuild.

## Layout

The host uses Flutter layout directly. Neither the host nor the gallery needs
Yoga, its native build hooks or a browser module. Use
`package:native_ui_core/tree.dart` for builders shared with Apple or DOM apps.

- Containers use `Flex` or `Wrap` with spacing, padding and alignment.
  Growing children share available space via tight `Flexible` widgets.
  Without a growing sibling, shrinking children use loose `Flexible` widgets.
  Flutter distributes these slots by weight. A wrapped child uses its
  basis as a preferred size and `Wrap` packs runs without flexing them.
- Use [responsive builders](../native_ui_core/README.md#responsive-builders)
  on the root or a nested container. Flutter supplies local constraints
  through `LayoutBuilder`. Read `context.flutterContext` inside a builder for
  inherited dependencies such as `MediaQuery.textScalerOf(context.flutterContext)`.
- On resize, Flutter keeps unchanged branches and resolves percentage sizes
  against the new constraints. The optional legacy `NativeUiHost.layout`
  callback still rebuilds all content because it can arbitrarily modify the tree.
- Dimensions and percentages resolve against bounded parent constraints,
  inside padding. An unbounded axis leaves percentage sizes to the widget.
  A child's size is ultimately constrained by its Flutter parent.
- Flutter measures text and action buttons with the current font and scale.
  Renderers may suggest sizes for controls that require bounded dimensions.
- Read child `frame` values after Flutter layout, for example in a post-frame
  callback. Hidden elements have zero frames. Control callbacks are still
  synchronous. Call `root.relayout()` after a batch of style edits.

## Supply a renderer

Extend `FlutterRenderer` in your own package.

- `measure(node)` optionally returns preferred dimensions in logical pixels.
  Its default, `Size.zero`, lets Flutter measure the widget on both axes.
- `build(context, node, children)` returns a Flutter widget. For a
  `FlutterContainer`, return the provided layout widget or wrap them in a
  decoration. For a `FlutterLabel`, use its text and font size. For a
  `FlutterControl`, switch on `node.spec` and use `node.value` for current
  state. Call `node.edit(next)` synchronously from user input or
  `node.activate()` for a push action. Programmatic value assignments
  never call the user callback. Check `node.isDisposed` after awaiting a
  dialog.

For a head start, import [renderer_support.dart](lib/renderer_support.dart)
and extend `ControlRenderer`. Implement `buildControl` and override
`measureControl` for custom sizes. Use `ControlEditor` to share editing state
with the other renderers. The [gallery adapter](example/lib/renderer.dart)
delegates control rendering and adds its own decorations and label styles.
If your renderer overrides `createPlatform()` and needs a different
platform subtype, give the host a new Flutter key.

## Run the shared gallery

From this directory with the Flutter SDK installed, run

```sh
flutter pub get
flutter test
cd example
flutter pub get
flutter test
flutter run -d chrome
```

On a Mac you can also run `flutter run -d macos`. Use the **Material** and
**Cupertino** switch in the sidebar or compact header. Both styles use the
same gallery and host, so the current page, navigation stack, control values
and text edits survive a switch. The **Names** selector changes API labels
independently of the control style.

The example imports the shared gallery from `native_ui_gallery/native_ui_gallery.dart`.
Only the example depends on the gallery and both renderers.
The Flutter packages resolve separately from the Dart workspace so the browser and Apple hosts can use Dart alone.

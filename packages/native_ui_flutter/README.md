# native_ui_flutter

Mount a shared `native_ui` builder in a Flutter app. The host owns the
retained Dart tree, applies Yoga frames to Flutter widgets and dispatches
edits to the builder's callbacks. The package imports Flutter's widgets
layer. The application or a separate design-system package supplies
the renderer.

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
It initializes Yoga, follows its constraints and can scroll a taller tree
when a custom `layout` callback sets the content height. Keep a stable
named builder. Flutter hot reload and builder replacement rebuild the tree
and restore edited values with compatible keys. Keep other state outside
the builder. Widget-local state such as focus can reset during a rebuild.

## Layout

Flutter supplies the host bounds. Yoga resolves the shared tree's flex,
spacing, wrapping and visibility rules using the renderer's preferred
control sizes. Flutter positions each child at its computed frame and
handles the layout inside that widget. Use ordinary Flutter layout around
the host, for example to give it the remaining space beside a sidebar.

## Supply a renderer

Extend `FlutterRenderer` in your own package. Each implementation provides
two methods.

- `measure(node)` returns a preferred `Size` in logical pixels for a leaf.
  Yoga applies constraints. Size labels using the same font as the widget.
- `build(context, node, children)` returns a Flutter widget. For a
  `FlutterContainer`, return the positioned children or wrap them in a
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

The example imports the shared gallery from `native_ui_zero/gallery.dart`.
Only the example depends on the gallery and both renderers.
The Flutter packages resolve separately
from the Dart workspace so the browser and Apple hosts can use Dart alone.

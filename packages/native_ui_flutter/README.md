# native_ui_flutter

Mount a shared `native_ui` builder in a Flutter app. The host owns the
retained Dart tree, applies Yoga frames to Flutter widgets and dispatches
edits to the builder's callbacks. The package imports Flutter's widgets
layer. The application or a separate design-system package supplies
the renderer.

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

See the [example renderer](example/lib/renderer.dart) and its
[input widgets](example/lib/inputs.dart) for all shared control types.
The example app uses `material_ui` and `cupertino_ui`. Other
design systems can provide their own measurements and widgets with the same contract.
Replacing a renderer on the same host remeasures the current tree.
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
Only the example depends on the gallery and the two design systems.
The Flutter package resolves separately
from the Dart workspace so the browser and Apple hosts can use Dart alone.

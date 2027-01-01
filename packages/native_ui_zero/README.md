# native_ui_zero

A Flutter Zero debug and release host for Apple Silicon macOS 14+. The root isolate
runs on the AppKit thread and the host manages one native window. See the
[workspace guide](../../README.md) for requirements and Git installation.

## Standalone app

For a generated app with components, signals and a test, follow the
[Zero template guide](../../templates#macos-with-zero). To use only the host,
start with an empty directory on Apple Silicon macOS 14+ with Git, Xcode 26+,
Python 3 and Dart 3.13+ installed. Save this as `pubspec.yaml`.

```yaml
name: tally
publish_to: none
environment:
  sdk: ^3.13.0
dependencies:
  native_ui_zero:
    git:
      url: https://github.com/flowhorn/dart-native-ui.git
      ref: f44b3d7e1266da68fba1366fb9e5c7512ac8c035
      path: packages/native_ui_zero
```

Create `bin/main.dart` with a named builder. The counter lives outside the
tree so a debug reload can rebuild the views with the current value.

```dart
import 'package:native_ui_zero/native_ui_zero.dart';

var count = 0;

Future<void> main() => runNativeUi(title: 'Tally', build: build);

void build(NativeElement root) {
  root.style
    ..gap = 12
    ..setPadding(.all, 24);
  final label = root.label('Count: $count');
  root.button('Add one', onPressed: () {
    count++;
    label.text = 'Count: $count';
  });
}
```

```sh
dart pub get
dart run -Dnative_ui.debug=true bin/main.dart
```

Click **Add one**, edit the button caption and save to try hot reload.
Run `dart run bin/main.dart` for a local AOT launch. The first run downloads
the matching engine tools and compiles Yoga and the AppKit bridge. The
launcher caches artifacts in `.dart_tool/native_ui_zero`. Signing and
notarizing a distributable app are separate steps.

## Bundle files

List files and folders in `resources` to copy them into the app. Use a path
next to the app's pubspec or `packages/name/path` for a dependency. Read them
with `resource`, which returns the location in the running app.

```dart
Future<void> main() => runNativeUi(
  build: build,
  resources: ['assets', 'packages/my_renderer/shaders'],
  onReady: (window) async {
    final shaders = Directory.fromUri(resource('packages/my_renderer/shaders'));
    while (!window.isClosed) {
      await drawFrame(shaders);
    }
  },
);
```

The tree stays alive until `onReady` returns, so a draw loop can finish its
last frame after the window closes.

## In the repository

From the repository root run `dart run packages/native_ui_zero/example/main.dart`.
The [example](example/main.dart) uses a native label and three AppKit buttons.
The [smoke test](example/smoke.dart) exercises button delivery and resize.

The [runtime manifest](tool/runtime.py) pins the framework, SDK tools,
compiler and engine notices to one revision of
[Flutter Zero](https://github.com/knopp/flutter_zero/tree/2750f4fc9e845f498151c1cb9b2aaab876158361).
Update all checksums and SDK byte ranges together when changing engine revisions.

## Examples and checks

The [interactive gallery](../../examples/gallery) is a separate application.
From the repository root, run `dart run examples/gallery/bin/main.dart --debug`.
The gallery, component library and signals are optional. If you previously
imported `package:native_ui_zero/gallery.dart`, follow the
[migration notes](../../examples/gallery#migrating-from-the-zero-gallery).

- [Control checks](example/controls_smoke.dart) verify native value updates
  and measurement. Run `tool/test_tracking.sh` to check tracking callbacks.
- [Navigation checks](test/navigation.dart) verify page restoration and
  disposal. Run `dart run packages/native_ui_zero/test/navigation.dart`.
- Metal view checks verify sizing, drawing, input, bundled files and
  disposal. Run `tool/test_metal_view.sh`.

## Hot reload

For a standalone application run `dart run -Dnative_ui.debug=true bin/main.dart`
or set `debug: true` in `runNativeUi`. The gallery also accepts `--debug`.
The default launcher builds a release binary without a VM service.

The debug launcher watches Dart sources used by the incremental compiler.
On save it sends the compiled changes to the local Dart VM service, then
calls `ext.flutter.reassemble`. The host builds a replacement Yoga tree
offscreen, swaps the content in the existing AppKit window and disposes
the old views. Compilation errors leave the last build running. If the
builder throws, its partial tree is discarded. Already loaded Dart code
and changes to your own model are not rolled back.

- Pass a **named function or instance method** as `build`. A previously
  captured inline closure can keep its old implementation. See the
  [counter](example/main.dart) and [gallery](../native_ui_gallery/lib/src/gallery.dart).
- Give controls a stable key unique in the window, for example
  `root.control(const TextField(), key: 'profile.name')`. On reload the
  same control type keeps edits in memory without firing callbacks.
  Untouched controls pick up new defaults. An out-of-range value falls
  back to the new initial value. Keyed text fields can also restore focus
  and selection. Undo history and native view identity are transient.
- Keep application state outside the builder. Recreate view references on
  each build. Use `window.root` to get the current tree. The gallery restores
  its page and stack depth explicitly. Unkeyed controls start fresh.
- Relaunch after changing native code, package dependencies, window or
  sidebar construction, `main`, `onReady`, or unsupported VM structure changes.
  The debug host runs on Apple Silicon macOS.

Run `python3 tool/test_hot_reload.py` from the workspace root to exercise a
real debug session, rejected edits, a failed build and state recovery.

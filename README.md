# Native UI for Dart

Build a tree of AppKit or UIKit controls in Dart. [Yoga](https://github.com/hippolabs-org/dart-yoga)
lays out each view in logical points. The operating system draws the controls,
measures their content and handles input.

## Try it on macOS

Use an Apple Silicon Mac with macOS 14+, Xcode selected, Python 3 and Dart
3.13 or later in the 3.x series. From the repository root, run

```sh
dart pub get
dart run packages/native_ui_zero/example/main.dart
```

The [Tally example](packages/native_ui_zero/example/main.dart) opens a resizable
AppKit window. Press **+ 1**, **− 1** or **Reset** to change the label.
Close the window to end the process.

The first run compiles Yoga and the AppKit bridge, then downloads about 19 MB
of checksum-pinned [Flutter Zero](https://github.com/knopp/flutter_zero)
runtime and compiler artifacts into `.dart_tool/native_ui_zero`. The launcher
uses the installed Dart SDK for build hooks and the matched Zero tools for
AOT compilation. It creates a temporary app bundle and leaves the SDK unchanged.
Rerun the command after edits. This release host has no hot reload.

## Pick a package

| Package | Use it for |
| --- | --- |
| [native_ui_appkit](packages/native_ui_appkit) | macOS views, buttons, labels, windows and raw AppKit bindings |
| [native_ui_uikit](packages/native_ui_uikit) | iOS views, buttons, labels and raw UIKit bindings in an existing host |
| [native_ui_core](packages/native_ui_core) | The `NativePlatform` and `NativeView` contracts and shared Apple view ownership |
| [native_ui](packages/native_ui) | Runtime backend selection, a retained tree and Yoga layout |
| [native_ui_zero](packages/native_ui_zero) | A single-window Flutter Zero host for macOS that re-exports `native_ui` |

Add the package you need as a Git dependency. Change both the key and the
last path component to select another package.

```yaml
dependencies:
  native_ui_zero:
    git:
      url: https://github.com/hippolabs-org/dart-native-ui.git
      path: packages/native_ui_zero
```

The platform packages depend on the small shared core. Either can be used
without the other backend, Yoga or Zero. When you depend on `native_ui`, the
native build hooks compile only the bridge for the target OS.

## Build a window

Save this as `bin/main.dart` in a project with the dependency above. Run
`dart pub get` and `dart run bin/main.dart`.

```dart
import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> main() => runNativeUi(
  title: 'Greeting',
  build: (root) {
    root.style
      ..alignItems = .center
      ..justifyContent = .center
      ..gap = 12;
    final greeting = root.label('Hello', fontSize: 24);
    root.button('Greet', onPressed: () => greeting.text = 'Hello from Dart!');
  },
);
```

The entry point runs first in the CLI and again inside Zero. Put app
initialization inside `build` or `onReady` to run it once. Zero owns the tree,
relays window resizes and disposes the controls on close.

## Embed in an existing application

Run on the platform main thread. A plain Dart CLI isolate cannot own native
controls. In your host, await `Yoga.initialize()`, create a `NativeElement.root()`,
populate it and call `root.layout(width: w, height: h)` on size changes.
The root selects macOS or iOS automatically. Supply `platform:` to inject your
own implementation. Import the corresponding backend to access
`(root.view as AppleView).handle` and attach that borrowed NSView or UIView to
the host. The iOS app supplies its own window and view controller.

- Set Yoga properties on `element.style`. Add children with `container()`,
  `label()` and `button()`. Label and button measurements use the native
  single-line intrinsic size.
- Changing `element.text` remeasures the control and relays out the tree.
  Call `root.relayout()` after a batch of style or structural edits.
- Button callbacks arrive asynchronously on the creating isolate.
  Detach and dispose the root when the host closes. Each element owns its
  children. Use the element API to change the tree and manage its lifetime.

## Verify

```sh
dart format --output=none --set-exit-if-changed packages
dart analyze
dart test packages/native_ui/test
dart run packages/native_ui_zero/example/smoke.dart
```

The last command needs a graphical Apple Silicon Mac. It clicks an AppKit
button, verifies the updated label's native size, resizes the window, checks
the Yoga coordinates and exits.

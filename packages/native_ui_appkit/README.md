# native_ui_appkit

Use the managed AppKit API in a main-thread Dart isolate with a running
NSApplication. To position a label without Yoga, create a view and set its
frame in points relative to its top-left origin.

```dart
import 'package:native_ui_appkit/native_ui_appkit.dart';

AppKitWindow showGreeting() {
  final kit = AppKit();
  final root = kit.container();
  final label = kit.label('Welcome', fontSize: 18);
  root.add(label);
  label.frame = (left: 20, top: 20, width: 240, height: 28);
  late final AppKitWindow window;
  window = AppKitWindow(
    root: root, title: 'Greeting', width: 300, height: 100,
    onResize: (width, height) {},
    onClose: () {
      window.dispose();
      label.dispose();
      root.dispose();
    },
  );
  return window;
}
```

The caller owns each view individually. The raw FFI functions in
[bindings.dart](lib/bindings.dart) target the [AppKit bridge](src/appkit.m).
Each create function returns a retained object. Release it once, before
closing any callback used by the object.

Use the shared control descriptions with `kit.control(Slider(value: 0.5))`.
For generated native classes and methods, import the optional
[native_ui_appkit_sdk](../native_ui_appkit_sdk) package.

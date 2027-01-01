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

AppKit labels write new text immediately. For repeated status changes, each
edited label can reuse up to eight recent measurements of short strings
(up to 128 UTF-16 code units). Applying an AppKit style clears them. After
changing fonts or text metrics through raw native handles, call
`root.invalidateMeasurements()` before relayout. With a standalone label,
call `invalidateMeasurements()` on its `MeasurementCache` instead.

Use the shared control descriptions with `kit.control(Slider(value: 0.5))`.

AppKit passes control configuration and values through typed FFI. The managed
`control`, `value` and synchronous `onChanged` APIs are unchanged. Rebuild the
native asset and restart the host when upgrading from the JSON bridge.

If you import `bindings.dart` directly, pass a zero-initialized `ControlConfig`
to `createControl`. AppKit copies configuration data during the call. Replace
the old `readValue` and `writeValue` calls with the matching pair for the control.

| Control value | Raw bindings | Representation |
| --- | --- | --- |
| Range | `readDouble`, `writeDouble` | Double |
| Integer, boolean, date | `readInteger`, `writeInteger` | Signed 64-bit integer, 0 or 1, or milliseconds since epoch |
| Text | `readString`, `writeString` | UTF-16 data and length in code units |

Free the data pointer returned by `readString` with `malloc.free` after copying
it. A null pointer signals an error. Write buffers are borrowed for the call.

For generated native classes and methods, import the optional
[native_ui_appkit_sdk](../native_ui_appkit_sdk) package.

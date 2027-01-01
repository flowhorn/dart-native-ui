# native_ui_uikit

Use UIKit on the iOS main thread. This package supplies views for an existing
application. Use the borrowed UIView pointer to add a root to a view controller.

```dart
import 'dart:ffi';
import 'package:native_ui_uikit/native_ui_uikit.dart';
import 'package:native_ui_uikit/bindings.dart' as raw;

void Function() mount(Pointer<Void> parent) {
  final kit = UIKit();
  final button = kit.button('Tap', onPressed: () => print('Tapped'));
  button.frame = (left: 20, top: 20, width: 120, height: 44);
  raw.addSubview(parent, button.handle);
  return button.dispose;
}
```

Call the returned cleanup function when unmounting. Disposal removes the view
and releases its callback. Each view is owned separately. Release children first.
The [raw bindings](lib/bindings.dart) call a small [UIKit bridge](src/uikit.m)
built by the Dart code asset hook for iOS.

Use the shared control descriptions with `kit.control(Slider(value: 0.5))`.

AppKit and UIKit share a [typed control interface](../native_ui_core/lib/src/apple_controls.dart).
The managed `control`, `value` and synchronous `onChanged` APIs are unchanged.
Rebuild the native asset and restart the host when upgrading from the JSON bridge.

For raw FFI, pass a zero-initialized `ControlConfig` to `createControl`. All
configuration buffers are borrowed for the call. Replace `readValue` and
`writeValue` with the matching pair of functions.

| Control value | Raw bindings | Representation |
| --- | --- | --- |
| Range | `readDouble`, `writeDouble` | Double at the boundary, with UIKit's native precision |
| Integer, boolean, date | `readInteger`, `writeInteger` | Signed 64-bit integer, 0 or 1, or milliseconds since epoch |
| Text | `readString`, `writeString` | UTF-16 data and length in code units |

Free the data pointer returned by `readString` with `malloc.free` after copying
it. A null pointer signals an error. Write buffers are borrowed for the call.

For generated native classes and methods, import the optional
[native_ui_uikit_sdk](../native_ui_uikit_sdk) package.

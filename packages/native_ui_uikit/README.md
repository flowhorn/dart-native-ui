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
For generated native classes and methods, import the optional
[native_ui_uikit_sdk](../native_ui_uikit_sdk) package.

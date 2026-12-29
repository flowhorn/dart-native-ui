# native_ui_uikit_sdk

Optional Dart FFI bindings for the Objective-C UIKit SDK. Import
`package:native_ui_uikit_sdk/uikit.dart` for the generated native names and
the managed UIKit API. Use the same main thread as the native host.

```dart
final kit = UIKit();
final indicator = UIPageControl();
root.mount(kit.view(indicator)).style
  ..width = 210
  ..height = 36;
```

See the [platform example](../../examples/native_names/bin/main.dart)
and [generation notes](../../tool/README.md). Check runtime OS availability
before calling SDK methods. Use the lightweight
[native_ui_uikit](../native_ui_uikit) package for shared controls alone.

# native_ui_appkit_sdk

Optional Dart FFI bindings for the Objective-C AppKit SDK. Import
`package:native_ui_appkit_sdk/appkit.dart` for the generated native names and
the managed AppKit API. Use the same main thread as the native host.

```dart
final kit = AppKit();
final indicator = NSLevelIndicator();
root.mount(kit.view(indicator)).style
  ..width = 210
  ..height = 36;
```

See the [platform example](../../examples/native_names/bin/main.dart)
and [generation notes](../../tool/README.md). Check runtime OS availability
before calling SDK methods. Use the lightweight
[native_ui_appkit](../native_ui_appkit) package for shared controls alone.

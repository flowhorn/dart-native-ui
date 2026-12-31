# native_ui_gallery

One Dart builder supplies the controls, navigation, sample data and SDK
index for the Flutter, AppKit and browser galleries. This package depends
only on `native_ui_core`. Host code supplies the styling and layout engine.

Use `Gallery().build` with a retained host. Keep one gallery instance per
host. The builder registers responsive styles directly on the root. See the
[Flutter example](../native_ui_flutter/example/lib/main.dart) and the
[Zero and DOM adapter](../native_ui_zero/lib/src/gallery/gallery.dart).

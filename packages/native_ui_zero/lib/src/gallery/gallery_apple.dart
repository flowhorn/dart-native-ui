import 'package:native_ui_appkit/native_ui_appkit.dart';

typedef GalleryStyle = AppKitStyle;

void decorateView(NativeView view, GalleryStyle role) => (view as AppleView).applyAppKitStyle(role);

void markStatus(NativeView view) {}

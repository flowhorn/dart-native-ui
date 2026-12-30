import 'package:native_ui_appkit/native_ui_appkit.dart';

import 'gallery_style.dart';

void decorateView(NativeView view, GalleryStyle role) =>
    (view as AppleView).applyAppKitStyle(AppKitStyle.values.byName(role.name));

void markStatus(NativeView view) {}

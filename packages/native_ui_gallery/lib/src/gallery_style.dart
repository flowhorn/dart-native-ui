import 'package:native_ui_core/tree.dart';

enum GalleryStyle { panel, separator, accentBackground, heading, secondary, number, glass }

/// An alternate gallery backend can supply the presentation for each role.
abstract interface class GalleryStyling implements NativePlatform {
  void decorateGalleryView(NativeView view, GalleryStyle role);
}

import 'package:native_ui_gallery/native_ui_gallery.dart' as shared;

import 'gallery_apple.dart' if (dart.library.js_interop) 'gallery_web.dart' as host;

/// The shared demo with native and DOM host decorations.
class Gallery extends shared.Gallery {
  Gallery() : super(decorateView: host.decorateView, markStatus: host.markStatus);
}

/// Native and DOM hosts for the shared retained tree.
library;

import 'package:native_ui_yoga/native_ui_yoga.dart' as yoga;

import 'src/apple_platform.dart' if (dart.library.js_interop) 'src/web_platform.dart';

export 'package:native_ui_yoga/native_ui_yoga.dart' hide Yoga;

export 'src/apple_platform.dart' if (dart.library.js_interop) 'src/web_platform.dart';

/// Load the native or browser engine for this isolate.
abstract final class Yoga {
  static Future<void> initialize({String? moduleUrl}) async {
    await yoga.Yoga.initialize(moduleUrl: moduleUrl);
    yoga.NativeElement.registerDefaultRoot(
      (platform) => yoga.NativeElement.root(
        platform: platform ?? defaultPlatform(),
        engine: const yoga.YogaLayoutEngine(),
      ),
    );
  }
}

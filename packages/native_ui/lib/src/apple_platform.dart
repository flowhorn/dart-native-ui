import 'dart:io';

import 'package:native_ui_appkit/native_ui_appkit.dart' show AppKit;
import 'package:native_ui_core/native_ui_core.dart';
import 'package:native_ui_uikit/native_ui_uikit.dart' show UIKit;

NativePlatform defaultPlatform() {
  if (Platform.isMacOS) return AppKit();
  if (Platform.isIOS) return UIKit();
  throw UnsupportedError('No native UI backend for ${Platform.operatingSystem}');
}

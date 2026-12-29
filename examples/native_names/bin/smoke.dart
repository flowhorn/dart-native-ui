import 'package:native_ui_appkit_sdk/appkit.dart' as ns;
import 'package:native_ui_zero/native_ui_zero.dart';

import 'main.dart' show buildExample;

Future<void> main() => runNativeUi(
  title: 'Native view check',
  build: buildExample,
  onReady: (window) {
    final mounted = window.root.children[1];
    final handle = (mounted.view as ns.AppleView).handle;
    final level = ns.NSLevelIndicator.fromPointer(handle.cast());
    if (level.doubleValue != 1 || mounted.frame.width != 210) {
      throw StateError('Unexpected level or frame');
    }
    print('Mounted NSLevelIndicator and verified its native value.');
    window.close();
  },
);

import 'package:native_ui_zero/native_ui_zero.dart';

import 'gallery.dart';

Future<void> main() {
  final gallery = Gallery();
  return runNativeUi(
    sidebar: gallery.sidebar,
    title: 'Native UI',
    width: 1160,
    height: 650,
    onReady: (window) => window.setMinimumSize(1080, 570),
    build: gallery.build,
  );
}

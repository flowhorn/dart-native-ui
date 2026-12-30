import 'package:native_ui_zero/native_ui_zero.dart';
import 'package:native_ui_zero/src/gallery/gallery.dart';

Future<void> main(List<String> args) {
  final gallery = Gallery();
  return runNativeUi(
    debug: args.contains('--debug') || const bool.fromEnvironment('native_ui.debug'),
    sidebar: gallery.sidebar,
    title: 'Native UI',
    width: 1160,
    height: 650,
    onReady: (window) => window.setMinimumSize(1080, 570),
    build: gallery.build,
  );
}

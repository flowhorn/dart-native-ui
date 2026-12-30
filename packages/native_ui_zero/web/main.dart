import 'package:native_ui/web.dart';
import 'package:native_ui_zero/src/gallery/gallery.dart';
import 'package:web/web.dart' as dom;

Future<void> main() async {
  final platform = WebPlatform();
  final gallery = Gallery();
  final sidebar = platform.control(gallery.sidebar);
  final host = dom.document.getElementById('gallery') as dom.HTMLElement;
  await WebHost.mount(
    host,
    debug: !const bool.fromEnvironment('dart.vm.product'),
    platform: platform,
    build: gallery.build,
    layout: gallery.layout,
  );
  final nav = sidebar.element..setAttribute('aria-label', 'Gallery pages');
  dom.document.getElementById('pages')!.appendChild(nav);
  dom.document.getElementById('loading')?.remove();
}

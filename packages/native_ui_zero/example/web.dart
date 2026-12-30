import 'package:native_ui/web.dart';
import 'package:web/web.dart' as dom;

import 'gallery.dart';

Future<void> main() async {
  final platform = WebPlatform();
  final gallery = Gallery();
  final sidebar = platform.control(gallery.sidebar);
  final host = dom.document.getElementById('gallery') as dom.HTMLElement;
  await WebHost.mount(host, platform: platform, build: gallery.build, layout: gallery.layout);
  final nav = sidebar.element..setAttribute('aria-label', 'Gallery pages');
  dom.document.getElementById('pages')!.appendChild(nav);
  dom.document.getElementById('loading')?.remove();
}

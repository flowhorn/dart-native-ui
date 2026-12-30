import 'package:native_ui/web.dart';

enum GalleryStyle { panel, separator, accentBackground, heading, secondary, number, glass }

void decorateView(NativeView view, GalleryStyle role) {
  final node = (view as WebView).element;
  node.classList.add('gallery-${role.name}');
  if (role == .heading) {
    node
      ..setAttribute('role', 'heading')
      ..setAttribute('aria-level', node.style.fontSize == '23px' ? '1' : '2');
  }
}

void markStatus(NativeView view) {
  (view as WebView).element.setAttribute('role', 'status');
}

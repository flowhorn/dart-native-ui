/// Attach a retained Yoga tree to a browser element and follow its size.
library;

import 'dart:js_interop';

import 'package:native_ui_web/native_ui_web.dart';
import 'package:web/web.dart' as dom;

import 'native_ui.dart';

export 'native_ui.dart';

export 'package:native_ui_web/native_ui_web.dart';

/// The host must have its own CSS width and height. This object owns its root.
final class WebHost {
  WebHost._(this.host, this.root, this._layout);
  final dom.HTMLElement host;
  final NativeElement root;
  final void Function(NativeElement root, double width, double height)? _layout;
  late final dom.ResizeObserver _observer;
  late final String _position;
  bool _disposed = false;

  static Future<WebHost> mount(
    dom.HTMLElement host, {
    required void Function(NativeElement root) build,
    WebPlatform? platform,
    void Function(NativeElement root, double width, double height)? layout,
  }) async {
    await Yoga.initialize();
    final root = NativeElement.root(platform: platform);
    final session = WebHost._(host, root, layout);
    session._position = host.style.position;
    if (dom.window.getComputedStyle(host).position == 'static') host.style.position = 'relative';
    session._observer = dom.ResizeObserver(
      ((JSArray<dom.ResizeObserverEntry> _, dom.ResizeObserver _) {
        if (!root.isDisposed) session.resize();
      }).toJS,
    );
    try {
      build(root);
      host.appendChild((root.view as WebView).element);
      session.resize();
      session._observer.observe(host);
      return session;
    } catch (_) {
      session.dispose();
      rethrow;
    }
  }

  void resize() {
    final width = host.clientWidth.toDouble();
    final height = host.clientHeight.toDouble();
    if (_layout case final layout?) {
      layout(root, width, height);
    } else {
      root.layout(width: width, height: height);
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _observer.disconnect();
    root.dispose();
    host.style.position = _position;
  }
}

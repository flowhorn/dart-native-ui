/// Attach a retained Yoga tree to a browser element and follow its size.
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:native_ui_web/native_ui_web.dart';
import 'package:web/web.dart' as dom;

import 'native_ui.dart';
import 'src/web_reload.dart';

export 'native_ui.dart';

export 'package:native_ui_web/native_ui_web.dart';

/// The host must have its own CSS width and height. This object owns its root.
final class WebHost {
  WebHost._(this.host, this._root, this._build, this._layout);
  final dom.HTMLElement host;
  NativeElement _root;
  NativeElement get root => _root;
  final void Function(NativeElement) _build;
  Timer? _reload;
  final void Function(NativeElement root, double width, double height)? _layout;
  late final dom.ResizeObserver _observer;
  late final String _position;
  bool _disposed = false;

  /// Use a named [build] function or method and [debug] with webdev
  /// --web-hot-reload to rebuild the tree in place after Dart edits.
  static Future<WebHost> mount(
    dom.HTMLElement host, {
    required void Function(NativeElement root) build,
    WebPlatform? platform,
    bool debug = const bool.fromEnvironment('native_ui.debug'),
    void Function(NativeElement root, double width, double height)? layout,
  }) async {
    await Yoga.initialize();
    final root = NativeElement.root(platform: platform);
    final session = WebHost._(host, root, build, layout);
    session._position = host.style.position;
    if (dom.window.getComputedStyle(host).position == 'static') host.style.position = 'relative';
    session._observer = dom.ResizeObserver(
      ((JSArray<dom.ResizeObserverEntry> _, dom.ResizeObserver _) {
        if (!session._disposed) session.resize();
      }).toJS,
    );
    try {
      build(root);
      host.appendChild((root.view as WebView).element);
      session.resize();
      session._observer.observe(host);
      (root.platform as WebPlatform).addThemeListener(session._restyle);
      if (debug) session._reload = watchReloads(session.reassemble);
      return session;
    } catch (_) {
      session.dispose();
      rethrow;
    }
  }

  /// Swap in a freshly built tree, restoring compatible keyed edits.
  /// If the build or layout fails the previous tree remains attached.
  void reassemble() {
    if (_disposed) throw StateError('Host disposed');
    final previous = _root;
    final restore = rememberFocus(previous);
    final next = previous.rebuilt(_build);
    try {
      _resize(next);
      host.replaceChild((next.view as WebView).element, (previous.view as WebView).element);
    } catch (_) {
      next.dispose();
      rethrow;
    }
    _root = next;
    previous.dispose();
    restore?.call(next);
  }

  void _restyle() {
    if (_disposed) return;
    _root.invalidateMeasurements();
    resize();
  }

  void resize() => _resize(_root);

  void _resize(NativeElement root) {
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
    (root.platform as WebPlatform).removeThemeListener(_restyle);
    _reload?.cancel();
    _observer.disconnect();
    root.dispose();
    host.style.position = _position;
  }
}

/// Native browser elements for Dart. No Flutter or Yoga runtime required.
library;

import 'dart:js_interop';
import 'dart:math' as math;

import 'package:native_ui_core/native_ui_core.dart';
import 'package:web/web.dart' as dom;

import 'src/styles.dart';

export 'package:native_ui_core/native_ui_core.dart';

part 'src/controls.dart';
part 'src/calendar.dart';
part 'src/symbols.dart';

dom.HTMLElement _tag(String tag, [String? text]) {
  final node = dom.document.createElement(tag) as dom.HTMLElement;
  if (text != null) node.textContent = text;
  if (tag == 'button') node.setAttribute('type', 'button');
  return node;
}

/// Creates ordinary HTML elements. Append [WebView.element] to a DOM host,
/// or let native_ui attach the complete Yoga tree.
final class WebPlatform implements ControlPlatform, GlassPlatform {
  WebPlatform({this.symbolBuilder, bool installStyles = true}) {
    if (installStyles && dom.document.getElementById('native-ui-web-styles') == null) {
      dom.document.head!.appendChild(
        dom.HTMLStyleElement()
          ..id = 'native-ui-web-styles'
          ..textContent = webStyles,
      );
    }
  }

  /// Supply custom icons for symbolic names. Return null for the built-in set.
  final dom.Element? Function(String name)? symbolBuilder;

  dom.Element _icon(String name) => symbolBuilder?.call(name) ?? _symbol(name);

  @override
  WebView container() => WebView._(_tag('div'), 'container');

  @override
  WebView glass({double cornerRadius = 18}) {
    if (!cornerRadius.isFinite || cornerRadius < 0) throw ArgumentError.value(cornerRadius);
    final view = container();
    view.element.classList.add('nui-glass');
    view.element.style.borderRadius = '${cornerRadius}px';
    return view;
  }

  @override
  WebView label(String text, {double fontSize = 14}) {
    if (!fontSize.isFinite || fontSize <= 0) throw ArgumentError.value(fontSize);
    return WebView._(_tag('span', text)..style.fontSize = '${fontSize}px', 'label');
  }

  @override
  WebView button(String title, {required void Function() onPressed}) {
    final button = WebView._(_tag('button', title), 'button');
    button._listen(button.element, 'click', onPressed);
    return button;
  }

  /// Mount a detached DOM element as a managed leaf.
  WebView wrap(dom.HTMLElement element) {
    if (element.parentNode != null) throw StateError('Expected a detached element');
    return WebView._(element, 'external');
  }

  @override
  WebControl<T> control<T>(Control<T> spec) => WebControl<T>._(this, spec);
}

base class WebView implements NativeView {
  WebView._(this.element, this._kind) {
    element.classList
      ..add('nui-view')
      ..add('nui-$_kind');
  }
  final dom.HTMLElement element;
  final String _kind;

  final _listeners = <void Function()>[];
  bool _disposed = false;
  bool get isDisposed => _disposed;
  ViewSize? _size;

  void _check() {
    if (_disposed) throw StateError('View disposed');
  }

  void _listen(dom.EventTarget node, String type, void Function() callback) {
    final handler = ((dom.Event _) {
      if (!_disposed) callback();
    }).toJS;
    node.addEventListener(type, handler);
    _listeners.add(() => node.removeEventListener(type, handler));
  }

  @override
  void add(NativeView child) {
    _check();
    if (_kind != 'container' || child is! WebView) {
      throw StateError('Expected a DOM container and child');
    }
    child._check();
    if (child.element.parentNode != null || child.element.contains(element)) {
      throw StateError('View already attached or cyclic');
    }
    element.appendChild(child.element);
  }

  @override
  set frame(ViewFrame value) {
    _check();
    if (!value.left.isFinite ||
        !value.top.isFinite ||
        !value.width.isFinite ||
        !value.height.isFinite ||
        value.width < 0 ||
        value.height < 0) {
      throw ArgumentError.value(value, 'frame');
    }
    element.style
      ..position = 'absolute'
      ..left = '${value.left}px'
      ..top = '${value.top}px'
      ..width = '${value.width}px'
      ..height = '${value.height}px';
    element.toggleAttribute('hidden', value.width == 0 || value.height == 0);
  }

  @override
  ViewSize get intrinsicSize {
    _check();
    if (_size != null) return _size!;
    // Measure unconstrained browser typography, even on an inactive page.
    final clone = element.cloneNode(true) as dom.HTMLElement;
    clone.removeAttribute('hidden');
    // A checked measurement copy would deselect the live radio in the same group.
    final radios = clone.querySelectorAll('input[type=radio]');
    for (var i = 0; i < radios.length; i++) {
      (radios.item(i)! as dom.Element).removeAttribute('name');
    }
    clone.style
      ..position = 'fixed'
      ..visibility = 'hidden'
      ..width = 'max-content'
      ..height = 'auto'
      ..left = '0'
      ..top = '0';
    dom.document.body!.appendChild(clone);
    try {
      final rect = clone.getBoundingClientRect();
      return (width: rect.width.ceilToDouble(), height: rect.height.ceilToDouble());
    } finally {
      clone.remove();
    }
  }

  @override
  set text(String value) {
    _check();
    if (_kind != 'label' && _kind != 'button') throw StateError('Expected label or button');
    element.textContent = value;
  }

  @override
  void activate() {
    _check();
    element.click();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final remove in _listeners) {
      remove();
    }
    _listeners.clear();
    element.remove();
  }
}

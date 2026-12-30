import 'dart:async';
import 'dart:js_interop';

import 'package:native_ui_web/native_ui_web.dart';
import 'package:web/web.dart' as dom;

import '../native_ui.dart';

// webdev --web-hot-reload supplies DDC library bundles. Its CLI doesn't
// offer --auto=reload yet, but the injected DWDS client supports that mode.
@JS(r'window.$dartReloadConfiguration')
external String? get _reloadMode;
@JS(r'window.$dartReloadConfiguration')
external set _reloadMode(String mode);
@JS('window.dartDevEmbedder')
external _Embedder? get _embedder;

extension type _Embedder(JSObject _) implements JSObject {
  external int? get hotReloadGeneration;
}

/// The generation advances only after DDC finishes linking the changed code.
/// Never replace an explicit restart/refresh setting or run a release timer.
Timer? watchReloads(void Function() reassemble) {
  final runtime = _embedder;
  var generation = runtime?.hotReloadGeneration;
  if (runtime == null || generation == null) return null;
  if (_reloadMode == 'ReloadConfiguration.none') {
    _reloadMode = 'ReloadConfiguration.hotReload';
  }
  if (_reloadMode != 'ReloadConfiguration.hotReload') return null;
  return Timer.periodic(const Duration(milliseconds: 80), (_) {
    final current = runtime.hotReloadGeneration;
    if (generation == current) return;
    generation = current;
    reassemble();
  });
}

// Common selection API of HTMLInputElement and HTMLTextAreaElement.
extension type _TextSelection(dom.HTMLElement _) {
  external int? get selectionStart;
  external int? get selectionEnd;
  external String? get selectionDirection;
  external void setSelectionRange(int start, int end, String direction);
}

/// Match a focused input, or the corresponding button/input within a group.
void Function(NativeElement)? rememberFocus(NativeElement root) {
  final active = dom.document.activeElement;
  if (active == null || !active.isA<dom.HTMLElement>()) return null;
  for (final entry in root.keyedControls.entries) {
    final node = (entry.value.view as WebView).element;
    if (!node.contains(active)) continue;
    final tag = active.localName;
    var index = 0;
    if (node != active) {
      final group = node.getElementsByTagName(tag);
      while (index < group.length && group.item(index) != active) {
        index++;
      }
    }
    final text = tag == 'input' || tag == 'textarea'
        ? _TextSelection(active as dom.HTMLElement)
        : null;
    final start = text?.selectionStart;
    final end = text?.selectionEnd;
    final direction = text?.selectionDirection;
    final left = active.scrollLeft;
    final top = active.scrollTop;
    return (next) {
      final match = next.keyedControls[entry.key];
      if (match == null || match.spec.runtimeType != entry.value.spec.runtimeType) return;
      final element = (match.view as WebView).element;
      final target = node == active ? element : element.getElementsByTagName(tag).item(index);
      if (target == null || target.localName != tag) return;
      (target as dom.HTMLElement).focus(dom.FocusOptions(preventScroll: true));
      if (start != null && end != null) {
        _TextSelection(target).setSelectionRange(start, end, direction ?? 'none');
      }
      target.scrollLeft = left;
      target.scrollTop = top;
    };
  }
  return null;
}

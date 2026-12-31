import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:native_ui_core/apple.dart';
import 'package:native_ui_core/native_ui_core.dart';

import 'bindings.dart' as ffi;

export 'package:native_ui_core/apple.dart' show AppleView, AppleControl;
export 'package:native_ui_core/native_ui_core.dart';

/// Creates UIKit views on the main thread of an existing application.
final class UIKit extends ApplePlatform {
  factory UIKit() {
    if (!Platform.isIOS) throw UnsupportedError('UIKit requires iOS');
    return UIKit._();
  }

  UIKit._()
    : super(
        onMainThread: ffi.onMainThread,
        createContainer: ffi.createContainer,
        createGlass: ffi.createGlass,
        createLabel: ffi.createLabel,
        createButton: ffi.createButton,
        createControl: _createControl,
        readValue: _readValue,
        writeValue: _writeValue,
        retainView: ffi.retainView,
        attach: ffi.addSubview,
        setText: ffi.setText,
        setFrame: ffi.setFrame,
        measure: ffi.measure,
        press: ffi.press,
        release: ffi.release,
      );
}

// UIKit's bridge still takes JSON. Keep the encoding local to this backend.
Handle _createControl(Control<Object?> spec, Action action) => using((arena) {
  final config = jsonEncode({'kind': spec.kind, ...spec.options});
  return ffi.createControl(config.toNativeUtf8(allocator: arena), action);
});

Object _readValue(Handle handle, Control<Object?> spec) {
  final pointer = ffi.readValue(handle);
  if (pointer == nullptr) throw StateError('Cannot read ${spec.kind}');
  try {
    final raw = jsonDecode(pointer.toDartString());
    if (spec is Control<bool>) return raw == true || raw == 1;
    if (spec is TemporalControl) {
      return DateTime.fromMillisecondsSinceEpoch((raw as num).round());
    }
    if (spec is RangeControl) return (raw as num).toDouble();
    return raw as Object;
  } finally {
    malloc.free(pointer);
  }
}

void _writeValue(Handle handle, Object? next) {
  final json = jsonEncode(next is DateTime ? next.millisecondsSinceEpoch : next);
  using((arena) => ffi.writeValue(handle, json.toNativeUtf8(allocator: arena)));
}

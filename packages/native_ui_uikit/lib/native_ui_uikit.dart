import 'dart:io';

import 'package:native_ui_core/apple.dart';

import 'bindings.dart' as ffi;

export 'package:native_ui_core/apple.dart' show AppleView, AppleControl;
export 'package:native_ui_core/native_ui_core.dart';

const _controls = AppleControlBindings(
  createControl: ffi.createControl,
  readDouble: ffi.readDouble,
  writeDouble: ffi.writeDouble,
  readInteger: ffi.readInteger,
  writeInteger: ffi.writeInteger,
  readString: ffi.readString,
  writeString: ffi.writeString,
);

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
        createControl: _controls.create,
        readValue: _controls.read,
        writeValue: _controls.write,
        retainView: ffi.retainView,
        attach: ffi.addSubview,
        moveBefore: ffi.moveBefore,
        setText: ffi.setText,
        setFrame: ffi.setFrame,
        measure: ffi.measure,
        press: ffi.press,
        release: ffi.release,
      );
}

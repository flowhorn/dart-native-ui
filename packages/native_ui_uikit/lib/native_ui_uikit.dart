import 'dart:io';

import 'package:native_ui_core/apple.dart';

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
        createLabel: ffi.createLabel,
        createButton: ffi.createButton,
        createControl: ffi.createControl,
        readValue: ffi.readValue,
        writeValue: ffi.writeValue,
        retainView: ffi.retainView,
        linkProgress: ffi.linkProgress,
        attach: ffi.addSubview,
        setText: ffi.setText,
        setFrame: ffi.setFrame,
        measure: ffi.measure,
        press: ffi.press,
        release: ffi.release,
      );
}

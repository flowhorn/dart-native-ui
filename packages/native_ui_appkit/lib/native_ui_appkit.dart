import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

import 'package:native_ui_core/apple.dart';

import 'bindings.dart' as ffi;

export 'package:native_ui_core/apple.dart' show AppleView, AppleControl;
export 'package:native_ui_core/native_ui_core.dart';

/// Creates AppKit views on the main thread of an existing application.
final class AppKit extends ApplePlatform {
  factory AppKit() {
    if (!Platform.isMacOS) throw UnsupportedError('AppKit requires macOS');
    return AppKit._();
  }

  AppKit._()
    : super(
        onMainThread: ffi.onMainThread,
        createContainer: ffi.createContainer,
        createLabel: ffi.createLabel,
        createButton: ffi.createButton,
        createControl: ffi.createControl,
        readValue: ffi.readValue,
        writeValue: ffi.writeValue,
        retainView: ffi.retainView,
        attach: ffi.addSubview,
        setText: ffi.setText,
        setFrame: ffi.setFrame,
        measure: ffi.measure,
        press: ffi.press,
        release: ffi.release,
      );
}

/// Hosts a borrowed root view. Dispose the window before disposing the tree.
final class AppKitWindow {
  AppKitWindow({
    required AppleView root,
    required String title,
    required double width,
    required double height,
    required void Function(double, double) onResize,
    required void Function() onClose,
  }) {
    _checkSize(width, height);
    if (!Platform.isMacOS || !ffi.onMainThread()) {
      throw StateError('AppKitWindow requires the macOS main thread');
    }
    final zone = Zone.current;
    _resize = NativeCallable<Void Function(Double, Double)>.isolateLocal(
      (double w, double h) => zone.runGuarded(() => onResize(w, h)),
    );
    _close = NativeCallable<Void Function()>.isolateLocal(zone.bindCallbackGuarded(onClose));
    try {
      _window = using(
        (arena) => ffi.openWindow(
          root.handle,
          title.toNativeUtf8(allocator: arena),
          width,
          height,
          _resize.nativeFunction,
          _close.nativeFunction,
        ),
      );
      if (_window == nullptr) {
        throw StateError(
          'Could not open window. Callbacks require a Dart isolate owned by the main thread',
        );
      }
    } catch (_) {
      _resize.close();
      _close.close();
      rethrow;
    }
  }

  Handle _window = nullptr;
  late final NativeCallable<Void Function(Double, Double)> _resize;
  late final NativeCallable<Void Function()> _close;

  void _checkSize(double width, double height) {
    if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
      throw ArgumentError('Expected positive finite window dimensions');
    }
  }

  void setMinimumSize(double width, double height) {
    _checkSize(width, height);
    if (_window == nullptr) throw StateError('Window disposed');
    ffi.minimumSize(_window, width, height);
  }

  void resize(double width, double height) {
    _checkSize(width, height);
    if (_window == nullptr) throw StateError('Window disposed');
    ffi.resizeWindow(_window, width, height);
  }

  void dispose() {
    if (_window == nullptr) return;
    ffi.closeWindow(_window);
    _window = nullptr;
    _resize.close();
    _close.close();
  }
}

/// Adaptive AppKit drawing roles for containers and text labels.
enum AppKitStyle { panel, separator, accentBackground, heading, secondary, number }

extension AppKitStyling on AppleView {
  void applyAppKitStyle(AppKitStyle style) {
    if (!Platform.isMacOS) throw UnsupportedError('AppKit requires macOS');
    ffi.style(handle, style.index);
  }
}

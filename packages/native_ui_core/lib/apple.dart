/// Common Dart ownership rules for retained NSView and UIView pointers.
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'native_ui_core.dart';

typedef Handle = Pointer<Void>;
typedef Action = Pointer<NativeFunction<Void Function()>>;

enum _Kind { container, label, button }

/// Each backend supplies its own symbols from an OS-specific native asset.
abstract base class ApplePlatform implements NativePlatform {
  ApplePlatform({
    required bool Function() onMainThread,
    required this._createContainer,
    required this._createLabel,
    required this._createButton,
    required this._attach,
    required this._setText,
    required this._setFrame,
    required this._measure,
    required this._press,
    required this._release,
  }) {
    if (!onMainThread()) {
      throw StateError('Create native controls on the main thread. Try native_ui_zero on macOS.');
    }
  }

  final Handle Function() _createContainer;
  final Handle Function(Pointer<Utf8>, double) _createLabel;
  final Handle Function(Pointer<Utf8>, Action) _createButton;
  final void Function(Handle, Handle) _attach;
  final void Function(Handle, Pointer<Utf8>) _setText;
  final void Function(Handle, double, double, double, double) _setFrame;
  final void Function(Handle, Pointer<Double>) _measure;
  final void Function(Handle) _press;
  final void Function(Handle) _release;

  @override
  AppleView container() => AppleView._(this, .container, _createContainer());

  @override
  AppleView label(String text, {double fontSize = 14}) {
    if (!fontSize.isFinite || fontSize <= 0) throw ArgumentError.value(fontSize, 'fontSize');
    return using(
      (arena) =>
          AppleView._(this, .label, _createLabel(text.toNativeUtf8(allocator: arena), fontSize)),
    );
  }

  @override
  AppleView button(String title, {required void Function() onPressed}) {
    late final AppleView view;
    final action = NativeCallable<Void Function()>.listener(() {
      if (!view.isDisposed) onPressed();
    });
    try {
      return view = using(
        (arena) => AppleView._(
          this,
          .button,
          _createButton(title.toNativeUtf8(allocator: arena), action.nativeFunction),
          action,
        ),
      );
    } catch (_) {
      action.close();
      rethrow;
    }
  }
}

final class AppleView implements NativeView {
  AppleView._(this._platform, this._kind, this._handle, [this._action]) {
    if (_handle == nullptr) throw StateError('Could not create native ${_kind.name}');
  }

  final ApplePlatform _platform;
  final _Kind _kind;
  Handle _handle;
  final NativeCallable<Void Function()>? _action;
  AppleView? _parent;
  bool get isDisposed => _handle == nullptr;

  /// Borrowed native view. Valid until [dispose].
  Handle get handle {
    if (isDisposed) throw StateError('View disposed');
    return _handle;
  }

  @override
  void add(NativeView child) {
    if (_kind != .container) throw StateError('Only containers can own subviews');
    if (child is! AppleView || child._platform.runtimeType != _platform.runtimeType) {
      throw ArgumentError('Expected a view from the same platform');
    }
    if (child._parent != null) throw StateError('View already attached');
    for (AppleView? ancestor = this; ancestor != null; ancestor = ancestor._parent) {
      if (ancestor == child) throw StateError('View hierarchy cycle');
    }
    _platform._attach(handle, child.handle);
    child._parent = this;
  }

  @override
  ViewSize get intrinsicSize => using((arena) {
    final size = arena<Double>(2);
    _platform._measure(handle, size);
    return (width: size[0], height: size[1]);
  });

  @override
  set frame(ViewFrame value) {
    if (!value.left.isFinite ||
        !value.top.isFinite ||
        !value.width.isFinite ||
        !value.height.isFinite ||
        value.width < 0 ||
        value.height < 0) {
      throw ArgumentError.value(value, 'frame');
    }
    _platform._setFrame(handle, value.left, value.top, value.width, value.height);
  }

  @override
  set text(String value) {
    if (_kind == .container) throw StateError('Containers have no text');
    using((arena) => _platform._setText(handle, value.toNativeUtf8(allocator: arena)));
  }

  @override
  void activate() {
    if (_kind != .button) throw StateError('Only buttons can be activated');
    _platform._press(handle);
  }

  @override
  void dispose() {
    if (isDisposed) return;
    _platform._release(handle);
    _handle = nullptr;
    _parent = null;
    _action?.close();
  }
}

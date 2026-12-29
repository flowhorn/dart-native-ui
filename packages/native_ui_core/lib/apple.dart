/// Common Dart ownership rules for retained NSView and UIView pointers.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'native_ui_core.dart';

typedef Handle = Pointer<Void>;
typedef Action = Pointer<NativeFunction<Void Function()>>;

enum _Kind { container, label, button, control, external }

/// Each backend supplies its own symbols from an OS-specific native asset.
abstract base class ApplePlatform implements ControlPlatform {
  ApplePlatform({
    required bool Function() onMainThread,
    required this._createContainer,
    required this._createLabel,
    required this._createButton,
    required this._createControl,
    required this._readValue,
    required this._writeValue,
    required this._retainView,
    required this._bindAction,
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

  final Handle Function(Pointer<Utf8>, Action) _createControl;
  final Pointer<Utf8> Function(Handle) _readValue;
  final void Function(Handle, Pointer<Utf8>) _writeValue;
  final Handle Function(Handle) _retainView;
  final void Function(Handle, Handle, Action) _bindAction;

  final Handle Function() _createContainer;
  final Handle Function(Pointer<Utf8>, double) _createLabel;
  final Handle Function(Pointer<Utf8>, Action) _createButton;
  final void Function(Handle, Handle) _attach;
  final void Function(Handle, Pointer<Utf8>) _setText;
  final void Function(Handle, double, double, double, double) _setFrame;
  final void Function(Handle, Pointer<Double>) _measure;
  final void Function(Handle) _press;
  final void Function(Handle) _release;

  /// Takes an independent retain on a detached NSView or UIView. The caller
  /// continues to own the original reference and any delegate or target.
  AppleView wrap(Pointer pointer) => AppleView._(this, .external, _retainView(pointer.cast()));

  // The listener is also the standalone raw API's callback. Bind a direct
  // trampoline only after the view is initialized and ready to receive input.
  V _interactive<V extends AppleView>(
    void Function(V)? onEvent,
    V Function(_Action? action) create,
  ) {
    late final V view;
    final action = onEvent == null
        ? null
        : _Action(() {
            if (!view.isDisposed) onEvent(view);
          });
    try {
      view = create(action);
    } catch (_) {
      action?.close();
      rethrow;
    }
    if (action != null) {
      try {
        _bindAction(view.handle, NativeApi.initializeApiDLData, action.direct.nativeFunction);
      } catch (_) {
        view.dispose();
        rethrow;
      }
    }
    return view;
  }

  @override
  AppleControl<T> control<T>(Control<T> spec) {
    final config = jsonEncode({'kind': spec.kind, ...spec.options});
    final changed = spec.onChanged;
    final view = _interactive<AppleControl<T>>(
      changed == null ? null : (view) => changed(view.value),
      (action) => using((arena) {
        final handle = _createControl(
          config.toNativeUtf8(allocator: arena),
          action?.queued.nativeFunction ?? nullptr,
        );
        return AppleControl._(this, handle, action, spec);
      }),
    );
    try {
      view.value = spec.initial;
      return view;
    } catch (_) {
      view.dispose();
      rethrow;
    }
  }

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
  AppleView button(String title, {required void Function() onPressed}) => _interactive<AppleView>(
    (_) => onPressed(),
    (action) => using(
      (arena) => AppleView._(
        this,
        .button,
        _createButton(title.toNativeUtf8(allocator: arena), action!.queued.nativeFunction),
        action,
      ),
    ),
  );
}

/// Both trampolines use the registration zone. Exceptions are reported to
/// Dart there, never unwound through a native target/action handler.
final class _Action {
  _Action(void Function() callback) {
    final guarded = Zone.current.bindCallbackGuarded(callback);
    direct = NativeCallable<Void Function()>.isolateLocal(guarded);
    queued = NativeCallable<Void Function()>.listener(guarded);
  }

  late final NativeCallable<Void Function()> direct;
  late final NativeCallable<Void Function()> queued;

  void close() {
    direct.close();
    queued.close();
  }
}

final class AppleView implements NativeView {
  AppleView._(this._platform, this._kind, this._handle, [this._action]) {
    if (_handle == nullptr) throw StateError('Could not create native ${_kind.name}');
  }

  final ApplePlatform _platform;
  final _Kind _kind;
  Handle _handle;
  final _Action? _action;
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
    if (_kind != .label && _kind != .button) {
      throw StateError('Set text on labels and buttons only');
    }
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

final class AppleControl<T> extends AppleView implements ControlView<T> {
  AppleControl._(ApplePlatform platform, Handle handle, _Action? action, this.spec)
    : super._(platform, .control, handle, action);

  final Control<T> spec;

  @override
  T get value {
    final pointer = _platform._readValue(handle);
    if (pointer == nullptr) throw StateError('Cannot read ${spec.kind}');
    try {
      final raw = jsonDecode(pointer.toDartString());
      if (spec is Toggle || spec is ActivityIndicator) return (raw == true || raw == 1) as T;
      if (spec is DatePicker) return DateTime.fromMillisecondsSinceEpoch((raw as num).round()) as T;
      if (spec is RangeControl) return (raw as num).toDouble() as T;
      return raw as T;
    } finally {
      malloc.free(pointer);
    }
  }

  @override
  set value(T next) {
    spec.validate(next);
    final json = jsonEncode(next is DateTime ? next.millisecondsSinceEpoch : next);
    using((arena) => _platform._writeValue(handle, json.toNativeUtf8(allocator: arena)));
  }
}

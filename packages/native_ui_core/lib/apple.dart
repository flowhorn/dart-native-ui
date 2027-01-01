/// Common Dart ownership rules for retained NSView and UIView pointers.
library;

import 'dart:async';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

import 'native_ui_core.dart';

part 'src/apple_controls.dart';

typedef Handle = Pointer<Void>;
typedef Action = Pointer<NativeFunction<Void Function()>>;

typedef _Action = NativeCallable<Void Function()>;

enum _Kind { container, label, button, control, external }

/// Each backend supplies its own symbols from an OS-specific native asset.
abstract base class ApplePlatform implements ControlPlatform, GlassPlatform {
  ApplePlatform({
    required bool Function() onMainThread,
    required this._createContainer,
    required this._createGlass,
    required this._createLabel,
    this._cacheLabelSizes = false,
    required this._createButton,
    required this._createControl,
    required this._readValue,
    required this._writeValue,
    required this._retainView,
    required this._attach,
    this._moveBefore,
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

  final Handle Function(Control<Object?>, Action) _createControl;
  final Object Function(Handle, Control<Object?>) _readValue;
  final void Function(Handle, Object?) _writeValue;
  final Handle Function(Handle) _retainView;

  final Handle Function() _createContainer;
  final Handle Function(double) _createGlass;
  final Handle Function(Pointer<Utf8>, double) _createLabel;
  final bool _cacheLabelSizes;
  final Handle Function(Pointer<Utf8>, Action) _createButton;
  final void Function(Handle, Handle) _attach;
  final void Function(Handle, Handle)? _moveBefore;
  final void Function(Handle, Pointer<Utf8>) _setText;
  final void Function(Handle, double, double, double, double) _setFrame;
  final void Function(Handle, Pointer<Double>) _measure;
  final void Function(Handle) _press;
  final void Function(Handle) _release;

  /// Takes an independent retain on a detached NSView or UIView. The caller
  /// continues to own the original reference and any delegate or target.
  AppleView wrap(Pointer pointer) => AppleView._(this, .external, _retainView(pointer.cast()));

  V _interactive<V extends AppleView>(
    void Function(V)? onEvent,
    V Function(_Action? action) create,
  ) {
    // Some native controls select a default row during construction.
    V? view;
    final action = onEvent == null
        ? null
        : _Action.isolateLocal(
            Zone.current.bindCallbackGuarded(() {
              final current = view;
              if (current != null && !current.isDisposed) onEvent(current);
            }),
          );
    try {
      return view = create(action);
    } catch (_) {
      action?.close();
      rethrow;
    }
  }

  @override
  AppleControl<T> control<T>(Control<T> spec) {
    final changed = spec.onChanged;
    final view = _interactive<AppleControl<T>>(
      changed == null ? null : (view) => changed(view.value),
      (action) => AppleControl._(
        this,
        _createControl(spec, action?.nativeFunction ?? nullptr),
        action,
        spec,
      ),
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
  AppleView glass({double cornerRadius = 18}) {
    if (!cornerRadius.isFinite || cornerRadius < 0) {
      throw ArgumentError.value(cornerRadius, 'cornerRadius');
    }
    return AppleView._(this, .container, _createGlass(cornerRadius));
  }

  @override
  AppleView label(String text, {double fontSize = 14}) {
    if (!fontSize.isFinite || fontSize <= 0) throw ArgumentError.value(fontSize, 'fontSize');
    return using((arena) {
      final handle = _createLabel(text.toNativeUtf8(allocator: arena), fontSize);
      return _cacheLabelSizes ? _Label(this, handle) : AppleView._(this, .label, handle);
    });
  }

  @override
  AppleView button(String title, {required void Function() onPressed}) => _interactive<AppleView>(
    (_) => onPressed(),
    (action) => using(
      (arena) => AppleView._(
        this,
        .button,
        _createButton(title.toNativeUtf8(allocator: arena), action!.nativeFunction),
        action,
      ),
    ),
  );
}

final class AppleView implements ReorderableView {
  AppleView._(this._platform, this._kind, this._handle, [this._action]) {
    if (_handle == nullptr) {
      final hint = _action == null
          ? ''
          : '. Callbacks require a Dart isolate owned by the main thread';
      throw StateError('Could not create native ${_kind.name}$hint');
    }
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
  void moveBefore(covariant AppleView child, covariant AppleView? reference) {
    if (child._parent != this || (reference != null && reference._parent != this)) {
      throw ArgumentError('Expected children of this container');
    }
    if (identical(child, reference)) return;
    final move = _platform._moveBefore;
    if (move == null) throw UnsupportedError('This platform cannot reorder children');
    move(child.handle, reference?.handle ?? nullptr);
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
  ViewSize get intrinsicSize {
    final size = malloc<Double>(2);
    try {
      _platform._measure(handle, size);
      return (width: size[0], height: size[1]);
    } finally {
      malloc.free(size);
    }
  }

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
    final text = value.toNativeUtf8();
    try {
      _platform._setText(handle, text);
    } finally {
      malloc.free(text);
    }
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

// AppKit plain labels have a fixed font and a single unconstrained intrinsic
// size for each string. Reuse a few recent measurements for status changes.
// The native text write still happens synchronously on every edit. Only
// allocate a cache for labels that are both edited and measured.
final class _Label extends AppleView implements MeasurementCache {
  _Label(ApplePlatform platform, Handle handle) : super._(platform, .label, handle);

  String? _pending;
  Map<String, ViewSize>? _sizes;

  @override
  set text(String value) {
    super.text = value;
    _pending = value.length <= 128 ? value : null;
  }

  @override
  ViewSize get intrinsicSize {
    final text = _pending;
    if (text == null || isDisposed) return super.intrinsicSize;
    _pending = null;
    final sizes = _sizes ??= {};
    final cached = sizes[text];
    if (cached != null) return cached;
    final size = super.intrinsicSize;
    if (sizes.length == 8) sizes.remove(sizes.keys.first);
    return sizes[text] = size;
  }

  @override
  void dispose() {
    invalidateMeasurements();
    super.dispose();
  }

  @override
  void invalidateMeasurements() {
    _pending = null;
    _sizes = null;
  }
}

final class AppleControl<T> extends AppleView implements ControlView<T> {
  AppleControl._(ApplePlatform platform, Handle handle, _Action? action, this.spec)
    : super._(platform, .control, handle, action);

  final Control<T> spec;

  @override
  T get value => _platform._readValue(handle, spec) as T;

  @override
  set value(T next) {
    spec.validate(next);
    _platform._writeValue(handle, next);
  }
}

/// A retained tree of native controls positioned by Yoga.
library;

import 'dart:collection';
import 'dart:math' as math;

import 'package:native_ui_core/native_ui_core.dart';
import 'package:yoga/yoga.dart';

import 'src/apple_platform.dart' if (dart.library.js_interop) 'src/web_platform.dart';

export 'src/apple_platform.dart' if (dart.library.js_interop) 'src/web_platform.dart';

export 'package:native_ui_core/native_ui_core.dart';
export 'package:yoga/yoga.dart';

part 'src/navigation.dart';

/// One native view and one Yoga node per element. A root owns all descendants.
/// Use [style] for Yoga styles only. Manage children and disposal through this API.
final class NativeElement {
  factory NativeElement.root({NativePlatform? platform}) {
    final backend = platform ?? defaultPlatform();
    return NativeElement._(backend, backend.container(), null, leaf: false);
  }

  NativeElement._(this._platform, this.view, this._parent, {required bool leaf}) {
    style = YogaNode(measure: leaf ? _measure : null);
    _leaf = leaf;
  }

  final NativePlatform _platform;
  final NativeView view;
  late final YogaNode style;
  late final bool _leaf;
  final NativeElement? _parent;
  final _children = <NativeElement>[];
  List<NativeElement> get children => UnmodifiableListView(_children);
  ViewSize? _viewport;
  bool _disposed = false;
  bool get isDisposed => _disposed;
  ViewFrame get frame => style.layout;

  YogaSize _measure(YogaConstraints constraints) {
    final size = view.intrinsicSize;
    double fit(double desired, double limit, YogaMeasureMode mode) => switch (mode) {
      .undefined => desired,
      .exactly => limit,
      .atMost => math.min(desired, limit),
    };
    return (
      width: fit(size.width, constraints.width, constraints.widthMode),
      height: fit(size.height, constraints.height, constraints.heightMode),
    );
  }

  NativeElement container() => _add(_platform.container, leaf: false);

  /// Use for small floating controls. Add children and set Yoga padding
  /// just as you would for a regular container.
  NativeElement glass({double cornerRadius = 18}) {
    final backend = _platform;
    if (backend is! GlassPlatform) throw UnsupportedError('Host has no glass container');
    return _add(() => backend.glass(cornerRadius: cornerRadius), leaf: false);
  }

  NativeElement label(String text, {double fontSize = 14}) =>
      _add(() => _platform.label(text, fontSize: fontSize));

  NativeElement button(String title, {required void Function() onPressed}) =>
      _add(() => _platform.button(title, onPressed: onPressed));

  NativePlatform get platform => _platform;

  /// Adds a managed platform view as a measured leaf. Ownership transfers
  /// to this tree. Use an explicit width/height for views without intrinsic size.
  NativeElement mount(NativeView view) => _add(() => view);

  NativeElement get _root => _parent?._root ?? this;
  Map<String, ControlElement<Object?>>? _restoring;

  late final _keyed = <String, ControlElement<Object?>>{};

  /// Keyed controls in this tree, indexed by their window-wide key.
  Map<String, ControlElement<Object?>> get keyedControls => UnmodifiableMapView(_root._keyed);

  /// Build a detached replacement at the same size, carrying over the values
  /// of controls with stable, unique keys. The caller still owns both trees.
  NativeElement rebuilt(void Function(NativeElement root) build) {
    _checkLive();
    if (_parent != null) throw StateError('Rebuild must start at the root');
    final previous = Map.of(_keyed);
    final next = NativeElement.root(platform: _platform).._restoring = previous;
    try {
      build(next);
      final size = _viewport;
      if (size != null) next.layout(width: size.width, height: size.height);
      return next;
    } catch (_) {
      next.dispose();
      rethrow;
    } finally {
      next._restoring = null;
    }
  }

  /// A stable [key] preserves edits across [rebuilt] without firing callbacks.
  ControlElement<T> control<T>(Control<T> spec, {String? key}) {
    _checkContainer();
    final backend = _platform;
    if (backend is! ControlPlatform) throw UnsupportedError('Host has no control catalog');
    final root = _root;
    if (key != null && root._keyed.containsKey(key)) {
      throw StateError('Duplicate control key: $key');
    }
    final element = _attach(ControlElement<T>._(backend, backend.control(spec), this, spec, key));
    if (key == null) return element;
    root._keyed[key] = element;
    final previous = root._restoring?.remove(key);
    if (previous is ControlElement<T> && previous.spec.runtimeType == spec.runtimeType) {
      final value = previous.value;
      if (value != previous.spec.initial) {
        try {
          spec.validate(value);
        } on RangeError {
          // A changed range or shorter list may invalidate an old selection.
          return element;
        }
        element.value = value;
      }
    }
    return element;
  }

  void _checkContainer() {
    _checkLive();
    if (_leaf) throw StateError('Only containers can own children');
  }

  NativeElement _add(NativeView Function() create, {bool leaf = true}) {
    _checkContainer();
    return _attach(NativeElement._(_platform, create(), this, leaf: leaf));
  }

  E _attach<E extends NativeElement>(E child) {
    try {
      style.addChild(child.style);
      view.add(child.view);
      _children.add(child);
    } catch (_) {
      child.dispose();
      rethrow;
    }
    return child;
  }

  /// Remeasures the control and reflows an already sized tree.
  set text(String value) {
    _checkLive();
    if (!_leaf) throw StateError('Containers have no text');
    view.text = value;
    style.markDirty();
    relayout();
  }

  /// Call on the root when the host changes size.
  void layout({required double width, required double height}) {
    _checkLive();
    if (_parent != null) throw StateError('Layout must start at the root');
    if (!width.isFinite || !height.isFinite || width < 0 || height < 0) {
      throw ArgumentError('Expected finite, non-negative layout dimensions');
    }
    _viewport = (width: width, height: height);
    style.calculateLayout(width: width, height: height);
    _apply();
  }

  /// Invalidate cached leaf measurements after a host font or theme change.
  void invalidateMeasurements() {
    _checkLive();
    if (_leaf) {
      style.markDirty();
    } else {
      for (final child in _children) {
        child.invalidateMeasurements();
      }
    }
  }

  /// Apply a batch of style or structural edits using the last host size.
  void relayout() {
    _checkLive();
    if (_parent != null) return _parent.relayout();
    final size = _viewport;
    if (size != null) layout(width: size.width, height: size.height);
  }

  ViewFrame? _applied;
  void _apply() {
    final next = frame;
    if (_applied != next) {
      view.frame = next;
      _applied = next;
    }
    // A hidden container already hides its descendants. New children in
    // such a subtree may have no computed size until Yoga displays it again.
    if (next.width == 0 && next.height == 0) return;
    for (final child in _children) {
      child._apply();
    }
  }

  void _checkLive() {
    if (_disposed) throw StateError('Element disposed');
  }

  /// Removes this subtree from the parent and releases all of its resources.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    while (_children.isNotEmpty) {
      _children.last.dispose();
    }
    _parent?._children.remove(this);
    view.dispose();
    style.dispose();
  }
}

final class ControlElement<T> extends NativeElement {
  ControlElement._(
    NativePlatform platform,
    this.controlView,
    NativeElement parent,
    this.spec,
    this.key,
  ) : super._(platform, controlView, parent, leaf: true);

  final Control<T> spec;

  @override
  void dispose() {
    if (!isDisposed && key != null) _root._keyed.remove(key);
    super.dispose();
  }

  final String? key;
  final ControlView<T> controlView;
  T get value => controlView.value;
  set value(T next) {
    _checkLive();
    // Value controls keep a stable intrinsic size across changes.
    controlView.value = next;
  }
}

/// Retained native controls shared by platform and widget hosts.
library;

import 'dart:async';
import 'dart:collection';

import 'native_ui_core.dart';

export 'native_ui_core.dart';

part 'src/layout.dart';
part 'src/navigation.dart';

typedef _Edits = Map<String, ({Type type, Object? value})>;

/// A retained view and its layout state. The root owns all descendants.
final class NativeElement {
  /// Hosts pass their engine explicitly. The native facade installs a
  /// default for callers of NativeElement.root during initialization.
  factory NativeElement.root({NativePlatform? platform, LayoutEngine? engine}) {
    if (engine == null) {
      final factory = _defaultRoot;
      if (factory == null) throw StateError('Initialize the host or pass a layout engine.');
      return factory(platform);
    }
    if (platform == null) throw ArgumentError.notNull('platform');
    return NativeElement._(platform, platform.container(), null, leaf: false, engine: engine);
  }

  static NativeElement Function(NativePlatform?)? _defaultRoot;
  static void registerDefaultRoot(NativeElement Function(NativePlatform?) create) {
    _defaultRoot ??= create;
  }

  NativeElement._(
    this._platform,
    this.view,
    this._parent, {
    required this._leaf,
    LayoutEngine? engine,
  }) : _engine = engine ?? _parent!._engine {
    _node = _createNode();
  }

  LayoutNode _createNode() {
    try {
      return _engine.createNode(view, leaf: _leaf);
    } catch (_) {
      view.dispose();
      rethrow;
    }
  }

  final LayoutEngine _engine;
  late final LayoutNode _node;
  LayoutStyle get style => _node;
  final NativePlatform _platform;
  final NativeView view;
  final bool _leaf;
  final NativeElement? _parent;
  final _children = <NativeElement>[];
  List<NativeElement> get children => UnmodifiableListView(_children);
  ViewSize? _viewport;
  bool _disposed = false;
  bool get isDisposed => _disposed;

  /// Flutter child frames are available after the Flutter layout pass.
  ViewFrame get frame => _node.frame;

  NativeElement container() => _add(_platform.container, leaf: false);

  /// Use for small floating controls. Add children and set padding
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
  _Edits? _restoring;

  late final _keyed = <String, ControlElement<Object?>>{};

  /// Keyed controls in this tree, indexed by their window-wide key.
  Map<String, ControlElement<Object?>> get keyedControls => UnmodifiableMapView(_root._keyed);

  /// Build a detached replacement at the same size, carrying over the values
  /// of controls with stable, unique keys. The caller still owns both trees.
  NativeElement rebuilt(void Function(NativeElement root) build) {
    _checkLive();
    if (_parent != null) throw StateError('Rebuild must start at the root');
    // Flutter may mount a nested layout builder after the old views have
    // been disposed. Keep only the edited values, never the old controls.
    final previous = <String, ({Type type, Object? value})>{};
    for (final entry in _keyed.entries) {
      final control = entry.value;
      final value = control.value;
      if (value != control.spec.initial) {
        previous[entry.key] = (type: control.spec.runtimeType, value: value);
      }
    }
    final next = NativeElement.root(platform: _platform, engine: _engine).._restoring = previous;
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
    if (previous != null && previous.type == spec.runtimeType) {
      final value = previous.value;
      if (value is T) {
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
      _node.addChild(child._node);
      view.add(child.view);
      _children.add(child);
    } catch (_) {
      child.dispose();
      rethrow;
    }
    return child;
  }

  /// Move an existing child to its final index without losing its native state.
  void moveChild(NativeElement child, int index) {
    _checkContainer();
    RangeError.checkValidIndex(index, _children);
    final from = _children.indexOf(child);
    if (from < 0) throw ArgumentError('Expected an attached child');
    if (from == index) return;
    final layout = _node;
    final parent = view;
    if (layout is! ReorderableLayout && parent is! ReorderableView) {
      throw UnsupportedError('This host cannot reorder children');
    }
    final before = index < from ? index : index + 1;
    if (parent is ReorderableView) {
      parent.moveBefore(child.view, before < _children.length ? _children[before].view : null);
    }
    if (layout is ReorderableLayout) layout.moveChild(from, index);
    _children.insert(index, _children.removeAt(from));
  }

  /// Updates the view immediately and reflows when layout depends on its text.
  set text(String value) {
    _checkLive();
    if (!_leaf) throw StateError('Containers have no text');
    view.text = value;
    _node.markDirty(relayout: relayout);
  }

  /// Configure this container's contents from the available space. Register
  /// during construction, then let the host drive layout. Do not call layout
  /// or relayout from the builder. Keep edits to this container's contents.
  void layoutBuilder(NativeLayoutBuilder builder) {
    _checkContainer();
    final node = _node;
    if (node is! LayoutBuilderNode) {
      throw UnsupportedError('This layout engine does not support responsive builders');
    }
    node.setLayoutBuilder(LayoutContext._(this, builder)._resolve);
  }

  /// Call on the root when the host changes size.
  void layout({required double width, required double height}) {
    _checkLive();
    if (_parent != null) throw StateError('Layout must start at the root');
    if (!width.isFinite || !height.isFinite || width < 0 || height < 0) {
      throw ArgumentError('Expected finite, non-negative layout dimensions');
    }
    _viewport = (width: width, height: height);
    _node.layout(width, height);
  }

  /// Invalidate cached leaf measurements after a host font or theme change.
  void invalidateMeasurements() {
    _checkLive();
    if (_leaf) {
      final leaf = view;
      if (leaf is MeasurementCache) leaf.invalidateMeasurements();
      _node.markDirty();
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

  void _checkLive() {
    if (_disposed) throw StateError('Element disposed');
  }

  List<void Function()>? _cleanup;

  /// Register cleanup for resources owned by this subtree, including when a
  /// host replaces it on reload. Callbacks run once in reverse registration order.
  /// The returned function cancels the registration before disposal.
  void Function() onDispose(void Function() callback) {
    _checkLive();
    (_cleanup ??= []).add(callback);
    return () => _cleanup?.remove(callback);
  }

  /// Removes this subtree from the parent and releases all of its resources.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    final cleanup = _cleanup;
    _cleanup = null;
    if (cleanup != null) {
      for (final callback in cleanup.reversed) {
        Zone.current.runGuarded(callback);
      }
    }
    while (_children.isNotEmpty) {
      _children.last.dispose();
    }
    _parent?._children.remove(this);
    view.dispose();
    _node.dispose();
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

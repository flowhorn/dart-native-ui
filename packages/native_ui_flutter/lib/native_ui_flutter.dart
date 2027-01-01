/// A design-system independent Flutter host for retained native_ui trees.
library;

import 'package:flutter/widgets.dart' as f;
import 'package:flutter/rendering.dart' show RenderBox;
import 'package:native_ui_core/tree.dart';

export 'package:native_ui_core/tree.dart';

part 'src/host.dart';
part 'src/layout.dart';

/// Implement in a widget library or in the application. Flutter lays out
/// the widget returned by [build] under its parent's constraints.
abstract class FlutterRenderer {
  const FlutterRenderer();

  FlutterPlatform createPlatform() => FlutterPlatform(this);

  /// Optional preferred dimensions for controls that need bounded space.
  /// A zero component leaves that axis to the widget and its constraints.
  f.Size measure(FlutterNode node) => f.Size.zero;

  f.Widget build(f.BuildContext context, FlutterNode node, f.Widget? children);
}

/// One platform per host. Subclasses can attach presentation metadata to nodes.
class FlutterPlatform implements ControlPlatform, GlassPlatform {
  FlutterPlatform(this._renderer);
  FlutterRenderer _renderer;
  FlutterRenderer get renderer => _renderer;
  void Function()? _changed;
  int _generation = 0;
  f.BuildContext? _layoutContext;

  @override
  FlutterContainer container() => FlutterContainer._(this, null);
  @override
  FlutterContainer glass({double cornerRadius = 18}) {
    if (!cornerRadius.isFinite || cornerRadius < 0) throw ArgumentError.value(cornerRadius);
    return FlutterContainer._(this, cornerRadius);
  }

  @override
  FlutterLabel label(String text, {double fontSize = 14}) {
    if (!fontSize.isFinite || fontSize <= 0) throw ArgumentError.value(fontSize);
    return FlutterLabel._(this, text, fontSize);
  }

  @override
  FlutterControl<String> button(String title, {required void Function() onPressed}) =>
      control(ActionButton(title, onPressed: onPressed));
  @override
  FlutterControl<T> control<T>(Control<T> spec) => FlutterControl._(this, spec);
}

sealed class FlutterNode implements NativeView {
  FlutterNode._(this.platform);
  final FlutterPlatform platform;
  FlutterContainer? _parent;
  bool _disposed = false;
  bool get isDisposed => _disposed;
  late final _FlutterLayoutNode _layout;
  final _key = f.GlobalKey();

  // A leaf edit invalidates just its own builder. Flutter propagates any
  // resulting size change to the enclosing flex or wrap automatically.
  void _rebuild() {
    if (_key.currentContext case f.Element element) element.markNeedsBuild();
  }

  void _check() {
    if (_disposed) throw StateError('Flutter view disposed');
  }

  @override
  ViewSize get intrinsicSize {
    _check();
    final size = platform.renderer.measure(this);
    return (width: size.width, height: size.height);
  }

  @override
  set frame(ViewFrame next) {
    _check();
    throw UnsupportedError('Flutter manages frames through widget constraints');
  }

  @override
  void add(NativeView child) => throw StateError('Only containers can own children');
  @override
  set text(String value) => throw StateError('This view has no text');
  @override
  void activate() => throw StateError('This view has no action');
  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _parent?._invalidate();
    _parent?._children.remove(this);
    _parent = null;
    platform._changed?.call();
  }

  // Keep the widget identity of clean siblings across responsive edits.
  // A renderer change or explicit host refresh invalidates the whole generation.
  int _generation = -1;
  f.Widget? _cached;

  void _invalidate() {
    // A nested LayoutBuilder is already rebuilding its own flex contents.
    if (_cached == null || (_parent != null && _layout._resolving)) return;
    _cached = null;
    _parent?._invalidate();
  }

  f.Widget _widget() {
    if (_generation != platform._generation) {
      _generation = platform._generation;
      _cached = null;
    }
    return _cached ??= f.Builder(
      key: _key,
      builder: (context) {
        final children = this is FlutterContainer ? _layout.buildChildren() : null;
        final renderer = platform.renderer;
        final widget = renderer.build(context, this, children);
        if (_parent == null) return widget;
        final preferred = renderer.measure(this);
        if (preferred == f.Size.zero) return widget;
        return f.SizedBox(
          width: preferred.width > 0 ? preferred.width : null,
          height: preferred.height > 0 ? preferred.height : null,
          child: widget,
        );
      },
    );
  }
}

final class FlutterContainer extends FlutterNode implements ReorderableView {
  FlutterContainer._(super.platform, this.glassRadius) : super._();
  final double? glassRadius;
  final _children = <FlutterNode>[];

  @override
  void moveBefore(covariant FlutterNode child, covariant FlutterNode? reference) {
    _check();
    if (child._parent != this || (reference != null && reference._parent != this)) {
      throw ArgumentError('Expected children of this container');
    }
    if (identical(child, reference)) return;
    _children.remove(child);
    _children.insert(reference == null ? _children.length : _children.indexOf(reference), child);
    _invalidate();
    platform._changed?.call();
  }

  @override
  void add(NativeView child) {
    _check();
    if (child is! FlutterNode || child.platform != platform || child._parent != null) {
      throw ArgumentError('Expected a detached view from the same Flutter platform');
    }
    child._check();
    for (FlutterNode? ancestor = this; ancestor != null; ancestor = ancestor._parent) {
      if (ancestor == child) throw StateError('Cyclic view tree');
    }
    _invalidate();
    child._parent = this;
    _children.add(child);
    platform._changed?.call();
  }
}

final class FlutterLabel extends FlutterNode {
  FlutterLabel._(super.platform, this._text, this.fontSize) : super._();
  final double fontSize;
  String _text;
  String get text => _text;
  @override
  set text(String next) {
    _check();
    _text = next;
    _rebuild();
  }
}

/// Call [edit] for user events. Assigning [value] updates the widget silently.
final class FlutterControl<T> extends FlutterNode implements ControlView<T> {
  FlutterControl._(super.platform, this.spec) : _value = spec.initial, super._();
  final Control<T> spec;
  T _value;
  @override
  T get value {
    _check();
    return _value;
  }

  @override
  set value(T next) {
    _check();
    spec.validate(next);
    _value = next;
    _rebuild();
  }

  void edit(T next) {
    value = next;
    spec.onChanged?.call(next);
  }

  @override
  void activate() {
    _check();
    spec.onChanged?.call(_value);
  }

  @override
  set text(String next) {
    if (spec is! ActionButton) throw StateError('Expected a button');
    value = next as T;
  }
}

/// Access Flutter inherited widgets during a responsive builder callback.
extension FlutterLayoutContext on LayoutContext {
  f.BuildContext get flutterContext {
    final view = element.view;
    if (view is FlutterNode) {
      final context = view.platform._layoutContext;
      if (context != null) return context;
    }
    throw StateError('Flutter context is only available during Flutter layout');
  }
}

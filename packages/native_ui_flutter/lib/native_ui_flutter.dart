/// A design-system independent Flutter host for retained native_ui trees.
library;

import 'package:flutter/widgets.dart' as f;
import 'package:native_ui/native_ui.dart';

export 'package:native_ui/native_ui.dart';

part 'src/host.dart';

/// Implement in a widget library or in the application. Sizes are logical
/// pixels before Yoga constraints. [build] receives the positioned children
/// for a container and null for a leaf.
abstract class FlutterRenderer {
  const FlutterRenderer();

  FlutterPlatform createPlatform() => FlutterPlatform(this);
  f.Size measure(FlutterNode node);
  f.Widget build(f.BuildContext context, FlutterNode node, f.Widget? children);
}

/// One platform per host. Subclasses can attach presentation metadata to nodes.
class FlutterPlatform implements ControlPlatform, GlassPlatform {
  FlutterPlatform(this._renderer);
  FlutterRenderer _renderer;
  FlutterRenderer get renderer => _renderer;
  void Function()? _changed;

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
  ViewFrame _frame = (left: 0, top: 0, width: 0, height: 0);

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
    if (next == _frame) return;
    _frame = next;
    platform._changed?.call();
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
    _parent?._children.remove(this);
    _parent = null;
    platform._changed?.call();
  }

  f.Widget _widget() => f.Builder(
    builder: (context) {
      f.Widget? children;
      if (this case FlutterContainer container) {
        children = f.Stack(
          fit: f.StackFit.expand,
          children: [
            for (final child in container._children)
              if (child._frame.width > 0 && child._frame.height > 0)
                f.Positioned(
                  key: f.ObjectKey(child),
                  left: child._frame.left,
                  top: child._frame.top,
                  width: child._frame.width,
                  height: child._frame.height,
                  child: child._widget(),
                ),
          ],
        );
      }
      return platform.renderer.build(context, this, children);
    },
  );
}

final class FlutterContainer extends FlutterNode {
  FlutterContainer._(super.platform, this.glassRadius) : super._();
  final double? glassRadius;
  final _children = <FlutterNode>[];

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
    platform._changed?.call();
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
    platform._changed?.call();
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

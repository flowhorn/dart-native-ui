/// Declarative Dart widgets for Native UI hosts.
library;

import 'dart:async';

import 'package:native_ui_core/tree.dart' as ui;

export 'package:native_ui_core/tree.dart'
    show NativeElement, LayoutConstraints, LayoutAlign, LayoutJustify, LayoutFlexDirection;

part 'src/tree.dart';
part 'src/widgets.dart';
part 'src/controls.dart';
part 'src/bindings.dart';

typedef WidgetBuilder = Widget Function(BuildContext context);
typedef ValueChanged<T> = void Function(T value);

/// An immutable description. Keys identify siblings, independently of native
/// control restoration IDs, which are unique across the host.
sealed class Widget {
  const Widget({this.key});
  final Object? key;

  /// Configure each new native output once, including replacement views.
  /// Useful for host styling that has no portable widget property.
  Widget onMount(void Function(ui.NativeElement) configure) => _OnMount(this, configure);

  /// Use as a host's build callback or mount into an existing container.
  ComponentTree mount(ui.NativeElement parent) => ComponentTree._(parent, this);
}

abstract interface class BuildContext {
  bool get mounted;
  Widget get widget;
  T? findAncestorWidgetOfExactType<T extends Widget>();
  T? findAncestorStateOfType<T extends State>();
}

/// Composes other widgets without inserting an extra native view.
abstract class Component extends Widget {
  const Component({super.key});
  Widget build(BuildContext context);
}

typedef StatelessWidget = Component;
typedef StatelessComponent = Component;

abstract class StatefulWidget extends Widget {
  const StatefulWidget({super.key});
  State createState();
}

typedef StatefulComponent = StatefulWidget;

/// Local state lives for as long as the widget retains its type and key.
abstract class State<T extends StatefulWidget> {
  _Element? _element;
  bool get mounted => _element?.mounted ?? false;
  BuildContext get context => _element ?? (throw StateError('State is detached'));
  T get widget => context.widget as T;

  void initState() {}
  void didUpdateWidget(covariant T oldWidget) {}
  void dispose() {}
  Widget build(BuildContext context);

  /// Run a synchronous mutation, then reconcile only this component's subtree.
  void setState(void Function() change) {
    final element = _element;
    if (element == null || !mounted) throw StateError('State is detached');
    if (element.building) throw StateError('Cannot call setState during build');
    change();
    if (mounted) element.tree._run(element.build);
  }
}

final class Builder extends Component {
  const Builder({super.key, required this.builder});
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) => builder(context);
}

final class _OnMount extends Component {
  _OnMount(this.child, this.configure) : super(key: child.key);
  final Widget child;
  final void Function(ui.NativeElement) configure;

  @override
  Widget build(BuildContext context) => child;
}

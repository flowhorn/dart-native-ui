part of '../native_ui_components.dart';

/// A mounted component tree. Hosts dispose it automatically. Keep the handle
/// to replace its widget or remove it independently of the surrounding UI.
final class ComponentTree {
  ComponentTree._(this._parent, Widget child) {
    _root = _Element(this, null, _Root(child), _parent, _parent.children.length);
    try {
      _run(_root.mount);
      _unregister = _parent.onDispose(() => _root.unmount(release: false));
    } catch (_) {
      _root.unmount();
      rethrow;
    }
  }

  final ui.NativeElement _parent;
  late final _Element _root;
  late final void Function() _unregister;
  bool get mounted => _root.mounted;

  void update(Widget next) {
    if (!mounted) throw StateError('Component tree is disposed');
    _run(() => _root.update(_Root(next)));
  }

  void dispose() {
    if (!mounted) return;
    _unregister();
    _run(_root.unmount);
  }

  // Batch structural changes. A leaf setter already updates its own view.
  bool _dirty = false;
  int _depth = 0;

  void _run(void Function() update, {bool inLayout = false}) {
    // Other component trees may have been inserted or removed alongside us.
    if (_depth == 0 && _root.index != 0 && _root.children.isNotEmpty) {
      _root.index = _parent.children.indexOf(_root.output);
    }
    _depth++;
    try {
      update();
    } finally {
      if (--_depth == 0 && _dirty) {
        _dirty = false;
        if (!inLayout && !_parent.isDisposed) _parent.relayout();
      }
    }
  }
}

// This transparent anchor lets update replace even the top-level widget.
final class _Root extends Component {
  const _Root(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

final class _Element implements BuildContext {
  _Element(this.tree, this.parent, this.widget, this.container, this.index);

  final ComponentTree tree;
  final _Element? parent;
  final ui.NativeElement container;
  int index;
  @override
  Widget widget;
  @override
  bool mounted = true;
  bool building = false;
  State? state;
  List<_Element> children = const [];
  ui.NativeElement? native;
  ui.LayoutConstraints? constraints;
  Object? lastInput;

  // Components have exactly one output but no platform node of their own.
  ui.NativeElement get output => native ?? children.single.output;
  int get slot => parent != null && parent!.native == null ? parent!.slot : index;

  @override
  T? findAncestorWidgetOfExactType<T extends Widget>() {
    for (var p = parent; p != null; p = p.parent) {
      if (p.widget.runtimeType == T) return p.widget as T;
    }
    return null;
  }

  @override
  T? findAncestorStateOfType<T extends State>() {
    for (var p = parent; p != null; p = p.parent) {
      if (p.state is T) return p.state as T;
    }
    return null;
  }

  void mount() {
    final current = widget;
    if (current is StatefulWidget) {
      final instance = current.createState();
      if (instance._element != null) throw StateError('createState must return a fresh State');
      state = instance;
      instance._element = this;
      instance.initState();
    } else if (current is _NativeWidget) {
      native = current._create(this);
      configureOutput();
      tree._dirty = true;
    }
    build(initial: true);
  }

  void configureOutput() {
    for (var p = parent; p != null && p.native == null; p = p.parent) {
      final owner = p.widget;
      if (owner is _OnMount) owner.configure(native!);
    }
  }

  void update(Widget next) {
    // A binding can update a leaf independently of its original widget.
    // Reconcile even a const leaf when its parent rebinds the source.
    if (identical(widget, next) && parent?.widget is! _LeafBinding) return;
    final old = widget;
    widget = next;
    if (next is StatefulWidget) state!.didUpdateWidget(old as StatefulWidget);
    if (next is _NativeWidget) next._patch(this, old as _NativeWidget);
    build();
  }

  void build({bool initial = false}) {
    if (building) throw StateError('Recursive build of ${widget.runtimeType}');
    building = true;
    try {
      switch (widget) {
        case Component component:
          _single(component.build(this), initial);
        case StatefulWidget():
          _single(state!.build(this), initial);
        case LayoutBuilder layout:
          if (constraints != null) _single(layout.builder(this, constraints!), false);
        case Container box:
          if (box.child != null) {
            _single(box.child!, initial);
          } else if (box.children.length == 1) {
            _single(box.children.first, initial);
          } else if (initial) {
            _mountChildren(box.children);
          } else {
            reconcile(box.children);
          }
        case _NativeWidget():
          break;
      }
    } finally {
      building = false;
    }
  }

  bool accepts(Widget next) =>
      widget.key == next.key &&
      widget.runtimeType == next.runtimeType &&
      (next is! _NativeWidget || next._compatible(widget as _NativeWidget));

  // New subtrees append in order. Only the caller inserting a subtree
  // among existing siblings needs to check the native slot.
  void _mountChildren(List<Widget> widgets) {
    if (widgets.isEmpty) return;
    Set<Object>? keys;
    for (final widget in widgets) {
      final key = widget.key;
      if (key != null && !(keys ??= <Object>{}).add(key)) {
        throw StateError('Duplicate sibling key: $key');
      }
    }
    // Register before mounting so a failed initState or build unwinds
    // every partial child through the normal unmount path.
    final result = children = <_Element>[];
    for (var i = 0; i < widgets.length; i++) {
      final child = _Element(tree, this, widgets[i], native!, i);
      result.add(child);
      child.mount();
    }
  }

  void _single(Widget next, bool initial) {
    if (initial) {
      final child = _Element(tree, this, next, native ?? container, native == null ? index : 0);
      children = [child];
      child.mount();
    } else if (children.length == 1 && children.first.accepts(next)) {
      final child = children.first;
      final before = child.output;
      child.update(next);
      if (before != child.output) _place(child, native == null ? slot : 0);
    } else {
      reconcile([next]);
    }
  }

  void reconcile(List<Widget> widgets) {
    if (widgets.isEmpty && children.isEmpty) return;
    // Match keyed children across moves and unkeyed children by position.
    // Validate before touching live controls, including on a failed build.
    final keyed = <Object, _Element>{for (final child in children) ?child.widget.key: child};
    final keys = <Object>{};
    final matches = <_Element?>[];
    final remaining = children.toSet();
    for (final (i, next) in widgets.indexed) {
      final key = next.key;
      if (key != null && !keys.add(key)) throw StateError('Duplicate sibling key: $key');
      final old = key == null ? (i < children.length ? children[i] : null) : keyed[key];
      final reuse = old != null && old.accepts(next);
      matches.add(reuse ? old : null);
      if (reuse) remaining.remove(old);
    }
    for (final child in remaining) {
      child.unmount();
    }
    final host = native ?? container;
    final result = <_Element>[];
    try {
      for (final (i, next) in widgets.indexed) {
        final position = native == null ? slot : i;
        final found = matches[i];
        final child = found ?? _Element(tree, this, next, host, position);
        result.add(child);
        child.index = position;
        if (found == null) {
          child.mount();
        } else {
          child.update(next);
        }
        _place(child, position);
      }
      children = result;
    } catch (_) {
      for (final child in result) {
        if (!children.contains(child)) child.unmount();
      }
      children = children.where((child) => child.mounted).toList();
      rethrow;
    }
  }

  void _place(_Element child, int position) {
    final host = native ?? container;
    final view = child.output;
    if (host.children[position] != view) {
      host.moveChild(view, position);
      tree._dirty = true;
    }
  }

  void unmount({bool release = true}) {
    if (!mounted) return;
    mounted = false;
    for (final child in children.reversed) {
      child.unmount(release: release && native == null);
    }
    children = const [];
    final instance = state;
    if (instance != null) {
      Zone.current.runGuarded(instance.dispose);
      instance._element = null;
    }
    if (release && native != null) {
      native!.dispose();
      tree._dirty = true;
    }
  }
}

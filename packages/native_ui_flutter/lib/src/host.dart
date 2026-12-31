part of '../native_ui_flutter.dart';

/// Mount a retained tree in a bounded Flutter region. The host owns the tree
/// and its platform. Use a stable named builder for stateful hot reload.
class NativeUiHost extends f.StatefulWidget {
  const NativeUiHost({super.key, required this.renderer, required this.build, this.layout});
  final FlutterRenderer renderer;
  final void Function(NativeElement root) build;
  final void Function(NativeElement root, double width, double height)? layout;

  @override
  f.State<NativeUiHost> createState() => _HostState();
}

class _HostState extends f.State<NativeUiHost> {
  late final _platform = widget.renderer.createPlatform().._changed = _changed;
  NativeElement? _root;
  bool _layingOut = false;
  bool _rebuild = false;

  void _changed() {
    if (mounted && !_layingOut && _platform._layoutContext == null) {
      setState(() => _platform._generation++);
    }
  }

  @override
  void didUpdateWidget(NativeUiHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.renderer != oldWidget.renderer) {
      _platform._renderer = widget.renderer;
      _platform._generation++;
    }
    if (widget.build != oldWidget.build) _rebuild = true;
  }

  @override
  void reassemble() {
    super.reassemble();
    _rebuild = true;
  }

  NativeElement _create() {
    final root = NativeElement.root(platform: _platform, engine: const FlutterLayoutEngine());
    try {
      widget.build(root);
      return root;
    } catch (_) {
      root.dispose();
      rethrow;
    }
  }

  f.Widget _layout(f.BuildContext context, f.BoxConstraints bounds) {
    if (!bounds.hasBoundedWidth || !bounds.hasBoundedHeight) {
      throw f.FlutterError('NativeUiHost needs bounded width and height.');
    }
    _layingOut = true;
    try {
      final old = _root;
      if (_rebuild && old != null) {
        _root = old.rebuilt(widget.build);
        old.dispose();
      }
      _rebuild = false;
      final root = _root ??= _create();
      final size = bounds.biggest;
      _platform._layoutContext = context;
      if (widget.layout case final layout?) {
        // Custom callbacks can change the style or structure at any size.
        layout(root, size.width, size.height);
        _platform._generation++;
      } else {
        root.layout(width: size.width, height: size.height);
      }
      final content = f.SizedBox(
        width: root.frame.width,
        height: root.frame.height,
        child: (root.view as FlutterNode)._widget(),
      );
      if (root.frame.height > size.height) {
        return f.SingleChildScrollView(child: content);
      }
      return content;
    } finally {
      _platform._layoutContext = null;
      _layingOut = false;
    }
  }

  @override
  f.Widget build(f.BuildContext context) => f.LayoutBuilder(builder: _layout);

  @override
  void dispose() {
    if (_root != null) {
      _platform._changed = null;
      _root!.dispose();
    }
    super.dispose();
  }
}

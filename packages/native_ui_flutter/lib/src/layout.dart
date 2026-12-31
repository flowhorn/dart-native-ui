part of '../native_ui_flutter.dart';

/// Retains style inputs, never a parallel tree of precomputed rectangles.
/// Flutter does the measuring, flex distribution, wrapping and positioning.
final class FlutterLayoutEngine implements LayoutEngine {
  const FlutterLayoutEngine();

  @override
  LayoutNode createNode(NativeView view, {required bool leaf}) {
    final node = view as FlutterNode;
    return node._layout = _FlutterLayoutNode(node);
  }
}

class _Length {
  const _Length(this.value, {this.percent = false});
  final double value;
  final bool percent;

  @override
  bool operator ==(Object other) =>
      other is _Length && other.value == value && other.percent == percent;

  @override
  int get hashCode => Object.hash(value, percent);

  double? resolve(double available) => !percent
      ? value
      : available.isFinite
      ? available * value / 100
      : null;
}

class _Edges {
  final values = <LayoutEdge, _Length>{};

  bool get hasPercentage => values.values.any((edge) => edge.percent);

  f.EdgeInsets resolve(double width, f.TextDirection direction) {
    final rtl = direction == f.TextDirection.rtl;
    double side(LayoutEdge edge, LayoutEdge axis, [LayoutEdge? logical]) =>
        (values[logical] ?? values[edge] ?? values[axis] ?? values[LayoutEdge.all])?.resolve(
          width,
        ) ??
        0;
    return f.EdgeInsets.fromLTRB(
      side(.left, .horizontal, rtl ? .end : .start),
      side(.top, .vertical),
      side(.right, .horizontal, rtl ? .start : .end),
      side(.bottom, .vertical),
    );
  }
}

final class _FlutterLayoutNode implements LayoutBuilderNode {
  _FlutterLayoutNode(this.view);
  final FlutterNode view;
  // Only the root has an explicit viewport. Child geometry belongs to Flutter.
  ViewFrame? _viewport;
  static const _zero = (left: 0.0, top: 0.0, width: 0.0, height: 0.0);

  RenderBox? get _box => view._key.currentContext?.findRenderObject() as RenderBox?;

  @override
  ViewFrame get frame {
    if (isDisposed) throw StateError('Layout node disposed');
    if (_viewport case final viewport?) return viewport;
    final box = _box;
    final parent = view._parent?._layout._box;
    if (parent == null || box == null || !box.hasSize || !box.attached) return _zero;
    final point = box.localToGlobal(f.Offset.zero, ancestor: parent);
    return (left: point.dx, top: point.dy, width: box.size.width, height: box.size.height);
  }

  @override
  bool get isDisposed => view.isDisposed;
  @override
  List<_FlutterLayoutNode> get children => view is FlutterContainer
      ? [for (final child in (view as FlutterContainer)._children) child._layout]
      : const [];

  // FlutterContainer owns the child list and handles attachment and disposal.
  @override
  void addChild(_FlutterLayoutNode child) {}
  @override
  void dispose() {}
  @override
  void markDirty({void Function()? relayout}) => view._rebuild();
  double Function(LayoutConstraints)? _builder;
  bool _resolving = false;

  @override
  void setLayoutBuilder(double Function(LayoutConstraints) resolve) {
    if (_builder != null) throw StateError('A container already has a layout builder');
    _builder = resolve;
    view._invalidate();
  }

  double _resolve(f.BuildContext context, double width, double height) {
    final platform = view.platform;
    final previous = platform._layoutContext;
    platform._layoutContext = context;
    _resolving = true;
    try {
      return _builder!((maxWidth: width, maxHeight: height));
    } finally {
      _resolving = false;
      platform._layoutContext = previous;
    }
  }

  @override
  void layout(double width, double height) {
    final context = view.platform._layoutContext;
    if (context != null && _builder != null) {
      final minimum = _resolve(context, width, height);
      if (height < minimum) height = minimum;
    }
    _viewport = (left: 0, top: 0, width: width, height: height);
    view.platform._changed?.call();
  }

  // Flex resolves its own direction, spacing and padding. The parent
  // resolves each child's dimensions, visibility, alignment and flex factor.
  T _content<T>(T old, T next) {
    if (old != next) view._invalidate();
    return next;
  }

  T _itemStyle<T>(T old, T next) {
    if (old != next) view._parent?._invalidate();
    return next;
  }

  LayoutDisplay _display = .flex;
  LayoutDisplay get display => _display;
  @override
  set display(LayoutDisplay value) => _display = _itemStyle(_display, value);
  LayoutFlexDirection _flexDirection = .column;
  LayoutFlexDirection get flexDirection => _flexDirection;
  @override
  set flexDirection(LayoutFlexDirection value) => _flexDirection = _content(_flexDirection, value);
  LayoutWrap _flexWrap = .noWrap;
  LayoutWrap get flexWrap => _flexWrap;
  @override
  set flexWrap(LayoutWrap value) => _flexWrap = _content(_flexWrap, value);
  LayoutAlign _alignItems = .stretch;
  LayoutAlign get alignItems => _alignItems;
  @override
  set alignItems(LayoutAlign value) => _alignItems = _content(_alignItems, value);
  LayoutAlign _alignSelf = .auto;
  LayoutAlign get alignSelf => _alignSelf;
  @override
  set alignSelf(LayoutAlign value) => _alignSelf = _itemStyle(_alignSelf, value);
  LayoutAlign _alignContent = .flexStart;
  LayoutAlign get alignContent => _alignContent;
  @override
  set alignContent(LayoutAlign value) => _alignContent = _content(_alignContent, value);
  LayoutJustify _justifyContent = .flexStart;
  LayoutJustify get justifyContent => _justifyContent;
  @override
  set justifyContent(LayoutJustify value) => _justifyContent = _content(_justifyContent, value);
  LayoutDirection _direction = .inherit;
  LayoutDirection get direction => _direction;
  @override
  set direction(LayoutDirection value) => _direction = _content(_direction, value);
  double _flexGrow = 0;
  double get flexGrow => _flexGrow;
  @override
  set flexGrow(double value) => _flexGrow = _itemStyle(_flexGrow, value);
  double _flexShrink = 0;
  double get flexShrink => _flexShrink;
  @override
  set flexShrink(double value) => _flexShrink = _itemStyle(_flexShrink, value);
  double? _aspectRatio;
  double? get aspectRatio => _aspectRatio;
  @override
  set aspectRatio(double? value) => _aspectRatio = _itemStyle(_aspectRatio, value);
  @override
  set flex(double v) {
    flexGrow = v > 0 ? v : 0;
    flexShrink = v < 0 ? -v : 0;
    _flexBasis = _itemStyle(_flexBasis, v > 0 ? const _Length(0) : null);
  }

  final _padding = _Edges();
  final _margin = _Edges();
  final _gap = <LayoutGutter, _Length>{};
  @override
  void setMargin(LayoutEdge edge, double value) =>
      _margin.values[edge] = _itemStyle(_margin.values[edge], _Length(value))!;
  @override
  void setMarginPercent(LayoutEdge edge, double value) =>
      _margin.values[edge] = _itemStyle(_margin.values[edge], _Length(value, percent: true))!;
  @override
  void setPadding(LayoutEdge edge, double value) =>
      _padding.values[edge] = _content(_padding.values[edge], _Length(value))!;
  @override
  void setPaddingPercent(LayoutEdge edge, double value) =>
      _padding.values[edge] = _content(_padding.values[edge], _Length(value, percent: true))!;
  @override
  set gap(double value) => setGap(.all, value);
  @override
  void setGap(LayoutGutter edge, double value) =>
      _gap[edge] = _content(_gap[edge], _Length(value))!;
  @override
  void setGapPercent(LayoutGutter edge, double value) =>
      _gap[edge] = _content(_gap[edge], _Length(value, percent: true))!;

  _Length? _width;
  @override
  set width(double v) => _width = _itemStyle(_width, _Length(v));
  @override
  set widthPercent(double v) => _width = _itemStyle(_width, _Length(v, percent: true));
  @override
  void setWidthAuto() => _width = _itemStyle(_width, null);
  _Length? _height;
  @override
  set height(double v) => _height = _itemStyle(_height, _Length(v));
  @override
  set heightPercent(double v) => _height = _itemStyle(_height, _Length(v, percent: true));
  @override
  void setHeightAuto() => _height = _itemStyle(_height, null);
  _Length? _flexBasis;
  @override
  set flexBasis(double v) => _flexBasis = _itemStyle(_flexBasis, _Length(v));
  @override
  set flexBasisPercent(double v) => _flexBasis = _itemStyle(_flexBasis, _Length(v, percent: true));
  @override
  void setFlexBasisAuto() => _flexBasis = _itemStyle(_flexBasis, null);
  _Length? _minWidth;
  @override
  set minWidth(double v) => _minWidth = _itemStyle(_minWidth, _Length(v));
  @override
  set minWidthPercent(double v) => _minWidth = _itemStyle(_minWidth, _Length(v, percent: true));
  _Length? _minHeight;
  @override
  set minHeight(double v) => _minHeight = _itemStyle(_minHeight, _Length(v));
  @override
  set minHeightPercent(double v) => _minHeight = _itemStyle(_minHeight, _Length(v, percent: true));
  _Length? _maxWidth;
  @override
  set maxWidth(double v) => _maxWidth = _itemStyle(_maxWidth, _Length(v));
  @override
  set maxWidthPercent(double v) => _maxWidth = _itemStyle(_maxWidth, _Length(v, percent: true));
  _Length? _maxHeight;
  @override
  set maxHeight(double v) => _maxHeight = _itemStyle(_maxHeight, _Length(v));
  @override
  set maxHeightPercent(double v) => _maxHeight = _itemStyle(_maxHeight, _Length(v, percent: true));

  bool get _row => flexDirection == .row || flexDirection == .rowReverse;

  // These styles use the parent's numeric constraints when constructing
  // wrappers. Flex and Wrap handle other size changes in their render objects.
  bool get _needsParentSize =>
      _width?.percent == true ||
      _height?.percent == true ||
      _flexBasis?.percent == true ||
      _minWidth?.percent == true ||
      _minHeight?.percent == true ||
      _maxWidth != null ||
      _maxHeight != null ||
      alignSelf == .stretch ||
      _margin.hasPercentage;

  f.Widget buildChildren() {
    if (_builder == null || view._parent == null) return _childrenWidget();
    return f.LayoutBuilder(
      builder: (context, bounds) {
        _resolve(context, bounds.maxWidth, bounds.maxHeight);
        return _childrenWidget();
      },
    );
  }

  f.Widget _childrenWidget() {
    final visible = children.where((child) => child.display != .none).toList();
    final growing = visible.any((child) => child.flexGrow > 0);
    final responsive =
        _padding.hasPercentage ||
        _gap.values.any((gap) => gap.percent) ||
        visible.any((child) => child._needsParentSize);
    final views = [for (final child in visible) child.view._widget()];
    // Cache widget identity only for this builder's lifetime. Relayout,
    // renderer changes and structural edits install a fresh builder.
    f.Widget? cached;
    f.TextDirection? cachedDirection;
    return f.LayoutBuilder(
      builder: (context, bounds) {
        final text = switch (direction) {
          .inherit => f.Directionality.maybeOf(context) ?? f.TextDirection.ltr,
          .ltr => f.TextDirection.ltr,
          .rtl => f.TextDirection.rtl,
        };
        final reusable = !responsive && bounds.hasBoundedWidth && bounds.hasBoundedHeight;
        if (reusable && cachedDirection == text && cached != null) return cached!;
        final padding = _padding.resolve(bounds.maxWidth, text);
        final inner = bounds.deflate(padding);
        final axis = _row ? f.Axis.horizontal : f.Axis.vertical;
        final main = _row ? inner.maxWidth : inner.maxHeight;
        final cross = _row ? inner.maxHeight : inner.maxWidth;
        final wrap = flexWrap != .noWrap;
        final reverseRows = (flexDirection == .rowReverse) != (!_row && flexWrap == .wrapReverse);
        final reverseColumns =
            (flexDirection == .columnReverse) != (_row && flexWrap == .wrapReverse);
        final horizontal = reverseRows
            ? (text == f.TextDirection.ltr ? f.TextDirection.rtl : f.TextDirection.ltr)
            : text;
        final vertical = reverseColumns ? f.VerticalDirection.up : f.VerticalDirection.down;
        double gapFor(LayoutGutter gutter, double max) =>
            (_gap[gutter] ?? _gap[LayoutGutter.all])?.resolve(max) ?? 0;
        final spacing = gapFor(_row ? .column : .row, main);
        final widgets = [
          for (final (i, child) in visible.indexed)
            _item(child, views[i], inner, text, wrap: wrap, growing: growing),
        ];
        final content = wrap
            ? f.Wrap(
                direction: axis,
                textDirection: horizontal,
                verticalDirection: vertical,
                spacing: spacing,
                runSpacing: gapFor(_row ? .row : .column, cross),
                alignment: _wrapAlignment(justifyContent.name),
                runAlignment: _wrapAlignment(alignContent.name),
                crossAxisAlignment: switch (alignItems) {
                  .center => f.WrapCrossAlignment.center,
                  .flexEnd => f.WrapCrossAlignment.end,
                  _ => f.WrapCrossAlignment.start,
                },
                children: widgets,
              )
            : f.Flex(
                direction: axis,
                textDirection: horizontal,
                verticalDirection: vertical,
                mainAxisSize: main.isFinite ? f.MainAxisSize.max : f.MainAxisSize.min,
                mainAxisAlignment: switch (justifyContent) {
                  .flexStart => f.MainAxisAlignment.start,
                  .flexEnd => f.MainAxisAlignment.end,
                  .center => f.MainAxisAlignment.center,
                  .spaceBetween => f.MainAxisAlignment.spaceBetween,
                  .spaceEvenly => f.MainAxisAlignment.spaceEvenly,
                  .spaceAround => f.MainAxisAlignment.spaceAround,
                },
                crossAxisAlignment: switch (alignItems) {
                  .stretch when cross.isFinite => f.CrossAxisAlignment.stretch,
                  .center => f.CrossAxisAlignment.center,
                  .flexEnd => f.CrossAxisAlignment.end,
                  .baseline when _row => f.CrossAxisAlignment.baseline,
                  _ => f.CrossAxisAlignment.start,
                },
                textBaseline: f.TextBaseline.alphabetic,
                spacing: spacing,
                children: widgets,
              );
        final padded = padding == f.EdgeInsets.zero
            ? content
            : f.Padding(padding: padding, child: content);
        final result = direction == .inherit
            ? padded
            : f.Directionality(textDirection: text, child: padded);
        if (reusable) {
          cachedDirection = text;
          cached = result;
        }
        return result;
      },
    );
  }

  f.WrapAlignment _wrapAlignment(String name) => switch (name) {
    'center' => f.WrapAlignment.center,
    'flexEnd' => f.WrapAlignment.end,
    'spaceAround' => f.WrapAlignment.spaceAround,
    'spaceBetween' => f.WrapAlignment.spaceBetween,
    'spaceEvenly' => f.WrapAlignment.spaceEvenly,
    _ => f.WrapAlignment.start,
  };

  f.Widget _item(
    _FlutterLayoutNode child,
    f.Widget item,
    f.BoxConstraints bounds,
    f.TextDirection text, {
    required bool wrap,
    required bool growing,
  }) {
    final maxW = bounds.maxWidth, maxH = bounds.maxHeight;
    final main = _row ? maxW : maxH;
    final margin = child._margin.resolve(maxW, text);
    final basis = child._flexBasis?.resolve(main);
    double? width = child._width?.resolve(maxW);
    double? height = child._height?.resolve(maxH);
    final fixedCross = _row ? height != null : width != null;
    if (basis != null && (wrap || child.flexGrow == 0)) {
      if (_row) {
        width = basis;
      } else {
        height = basis;
      }
    }
    final minW = child._minWidth?.resolve(maxW) ?? 0;
    final minH = child._minHeight?.resolve(maxH) ?? 0;
    final limitW = child._maxWidth?.resolve(maxW) ?? double.infinity;
    final limitH = child._maxHeight?.resolve(maxH) ?? double.infinity;
    final limits = f.BoxConstraints(
      minWidth: minW.clamp(0, limitW),
      maxWidth: limitW,
      minHeight: minH.clamp(0, limitH),
      maxHeight: limitH,
    );
    if (child.aspectRatio case final ratio?) {
      item = f.AspectRatio(aspectRatio: ratio, child: item);
    }
    if (width != null || height != null) {
      item = f.SizedBox(width: width, height: height, child: item);
    }
    if (limits != const f.BoxConstraints()) {
      item = f.ConstrainedBox(constraints: limits, child: item);
    }
    final align = child.alignSelf == .auto ? alignItems : child.alignSelf;
    final crossLimit = _row ? limitH : limitW;
    final crossExtent = _row ? maxH : maxW;
    final explicitCross = fixedCross || crossLimit < crossExtent;
    if (!wrap &&
        align == .stretch &&
        !explicitCross &&
        crossExtent.isFinite &&
        alignItems != .stretch) {
      item = _row
          ? f.SizedBox(height: bounds.deflate(margin).maxHeight, child: item)
          : f.SizedBox(width: bounds.deflate(margin).maxWidth, child: item);
    } else if (!wrap &&
        ((child.alignSelf != .auto && align != .stretch) ||
            (explicitCross && alignItems == .stretch))) {
      final position = switch (align) {
        .center => 0.0,
        .flexEnd => 1.0,
        _ => -1.0,
      };
      item = f.Align(
        alignment: f.AlignmentDirectional(_row ? 0 : position, _row ? position : 0),
        widthFactor: _row ? 1 : null,
        heightFactor: _row ? null : 1,
        child: item,
      );
    }
    if (margin != f.EdgeInsets.zero) item = f.Padding(padding: margin, child: item);
    final flex = child.flexGrow > 0
        ? child.flexGrow
        : growing
        ? 0.0
        : child.flexShrink;
    if (!wrap && main.isFinite && flex > 0) {
      return f.Flexible(
        key: f.ObjectKey(child),
        flex: (flex * 1000).round().clamp(1, 0x7fffffff),
        fit: child.flexGrow > 0 ? f.FlexFit.tight : f.FlexFit.loose,
        child: item,
      );
    }
    return f.KeyedSubtree(key: f.ObjectKey(child), child: item);
  }
}

import 'dart:collection';
import 'dart:math' as math;

import 'package:native_ui_core/tree.dart';
import 'package:yoga/yoga.dart';

export 'package:native_ui_core/tree.dart';
export 'package:yoga/yoga.dart';

/// Lays out AppKit, UIKit and DOM views and applies frames synchronously.
final class YogaLayoutEngine implements LayoutEngine {
  const YogaLayoutEngine();
  @override
  LayoutNode createNode(NativeView view, {required bool leaf}) => _YogaNode(view, leaf);
}

/// Access advanced Yoga-only styling on native and DOM hosts.
extension YogaStyles on LayoutStyle {
  YogaNode get yoga => (this as _YogaNode)._generalStyle;
}

final class _YogaNode implements LayoutBuilderNode {
  _YogaNode(this.view, this._leaf) {
    node = YogaNode(measure: _leaf ? _measure : null);
  }

  final NativeView view;
  final bool _leaf;
  late final YogaNode node;
  _YogaNode? _parent;
  final _children = <_YogaNode>[];
  ViewFrame? _applied;
  ViewSize? _viewport;
  bool _measured = false;

  double Function(LayoutConstraints)? _builder;
  LayoutConstraints? _lastConstraints;
  double _minHeight = 0;
  Set<_YogaNode>? _nested;

  @override
  void setLayoutBuilder(double Function(LayoutConstraints) resolve) {
    if (_builder != null) throw StateError('A container already has a layout builder');
    _builder = resolve;
    final root = _root;
    root._canStretch = false;
    root._viewport = null;
    if (_parent != null) (root._nested ??= {}).add(this);
  }

  void _resolve(double width, double height) {
    final constraints = (maxWidth: width, maxHeight: height);
    if (_lastConstraints == constraints) return;
    _minHeight = _builder!(constraints);
    _lastConstraints = constraints;
  }

  // A column with default stretch, fixed-height leaves and fixed insets can
  // reuse Yoga's vertical geometry when only the viewport width changes.
  // Keep the eligibility check conservative, especially for escaped nodes.
  _YogaNode get _root => _parent?._root ?? this;
  bool _canStretch = true;
  bool _stretched = false;
  bool _fixedHeight = false;
  double _paddingBound = 0;

  // Bring Yoga up to date before a mutation so its dirty flags and last
  // computed geometry keep their usual meaning, even before relayout().
  YogaNode get _edit {
    final root = _root;
    if (root._stretched && root._viewport != null) root._calculate(root._viewport!);
    return node;
  }

  // Raw handles can be held and mutated later, including via parent/children.
  // Synchronize the backing Yoga tree before handing one out.
  YogaNode get _generalStyle {
    _root._canStretch = false;
    return _edit;
  }

  @override
  List<LayoutStyle> get children => UnmodifiableListView(_children);
  @override
  ViewFrame get frame => _root._stretched && _applied != null ? _applied! : node.layout;
  @override
  bool get isDisposed => node.isDisposed;

  @override
  void addChild(_YogaNode child) {
    _edit.addChild(child.node);
    if (!child._canStretch) _root._canStretch = false;
    child._parent = this;
    _children.add(child);
  }

  @override
  void dispose() {
    if (_builder != null) _root._nested?.remove(this);
    _edit.dispose();
    _parent?._children.remove(this);
    _parent = null;
  }

  @override
  void markDirty({void Function()? relayout}) {
    // A constrained leaf that Yoga never measured has no intrinsic size in
    // the cache. New constraints can still measure its current text later.
    if (!_measured && relayout != null && _applied != null) {
      final root = _root;
      if (root._viewport != null && !root.node.isDirty && !root.node.hasNewLayout) return;
    }
    _edit.markDirty();
    relayout?.call();
  }

  @override
  void layout(double width, double height) {
    if (_builder != null) {
      _resolve(width, height);
      height = math.max(height, _minHeight);
    }
    final size = (width: width, height: height);
    final previous = _viewport;
    if (previous != null && !node.isDirty && !node.hasNewLayout) {
      if (previous == size) return;
      final delta = width - previous.width;
      if (_canStretch &&
          height == previous.height &&
          _exactWidth(width) &&
          _exactWidth(previous.width) &&
          _fits(delta)) {
        _stretched = true;
        // A partial frame write must not become the next resize baseline.
        _viewport = null;
        _stretch(delta);
        _viewport = size;
        return;
      }
    }
    _calculate(size);
  }

  // Yoga rounds to the pixel grid and stores geometry as 32-bit floats.
  static bool _exactWidth(double width) => width <= (1 << 24) && width == width.truncateToDouble();

  // A collapsed box can have consumed only part of its padding or margins.
  // Let Yoga resolve both transitions across that boundary.
  bool _fits(double delta) {
    final old = _applied;
    if (old == null || old.width <= _paddingBound || old.width + delta <= _paddingBound) {
      return false;
    }
    if (_leaf) return _fixedHeight && !_measured;
    for (final child in _children) {
      if (!child._fits(delta)) return false;
    }
    return true;
  }

  void _stretch(double delta) {
    final old = _applied!;
    final next = (left: old.left, top: old.top, width: old.width + delta, height: old.height);
    view.frame = next;
    _applied = next;
    if (_leaf) return;
    for (final child in _children) {
      child._stretch(delta);
    }
  }

  void _calculate(ViewSize size) {
    _viewport = null;
    node.calculateLayout(width: size.width, height: size.height);
    // Local bounds are known only after Yoga has sized the parent. Resolve
    // pending styles before any frames reach the native views.
    final nested = _nested;
    if (nested != null && nested.isNotEmpty) {
      for (var pass = 0; ; pass++) {
        final pending = nested.toList();
        for (final child in pending) {
          if (child.isDisposed) continue;
          final box = child.node.layout;
          child._resolve(box.width, box.height);
        }
        if (!node.isDirty && pending.length == nested.length) break;
        if (pass > nested.length + 4) {
          throw StateError('Responsive layout did not converge. Check size-dependent styles.');
        }
        node.calculateLayout(width: size.width, height: size.height);
      }
    }
    _apply(force: _stretched);
    _stretched = false;
    _viewport = size;
  }

  void _apply({required bool force}) {
    // Check layout flags only where they can prune a subtree. On leaves,
    // reading and clearing the flag adds two bridge calls per resize.
    if (!force && !_leaf && _applied != null && !node.hasNewLayout) return;
    final next = node.layout;
    if (_applied != next) {
      view.frame = next;
      _applied = next;
    }
    if (_leaf) return;
    if (next.width != 0 || next.height != 0) {
      for (final child in _children) {
        child._apply(force: force);
      }
    }
    // A failed write must remain eligible for retry.
    node.markLayoutSeen();
  }

  YogaSize _measure(YogaConstraints constraints) {
    _measured = true;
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

  YogaNode _fixedInset(double value) =>
      value >= 0 && value == value.truncateToDouble() ? _edit : _generalStyle;

  @override
  set width(double value) => _generalStyle.width = value;
  @override
  set widthPercent(double value) => _generalStyle.widthPercent = value;
  @override
  void setWidthAuto() => _generalStyle.setWidthAuto();
  @override
  set height(double value) {
    _edit.height = value;
    _fixedHeight = value.isFinite && value >= 0;
  }

  @override
  set heightPercent(double value) => _generalStyle.heightPercent = value;
  @override
  void setHeightAuto() => _generalStyle.setHeightAuto();
  @override
  set flexBasis(double value) => _generalStyle.flexBasis = value;
  @override
  set flexBasisPercent(double value) => _generalStyle.flexBasisPercent = value;
  @override
  void setFlexBasisAuto() => _generalStyle.setFlexBasisAuto();
  @override
  set minWidth(double value) => _generalStyle.minWidth = value;
  @override
  set minWidthPercent(double value) => _generalStyle.minWidthPercent = value;
  @override
  set minHeight(double value) => _generalStyle.minHeight = value;
  @override
  set minHeightPercent(double value) => _generalStyle.minHeightPercent = value;
  @override
  set maxWidth(double value) => _generalStyle.maxWidth = value;
  @override
  set maxWidthPercent(double value) => _generalStyle.maxWidthPercent = value;
  @override
  set maxHeight(double value) => _generalStyle.maxHeight = value;
  @override
  set maxHeightPercent(double value) => _generalStyle.maxHeightPercent = value;
  @override
  set flexGrow(double value) => _generalStyle.flexGrow = value;
  @override
  set flexShrink(double value) => _generalStyle.flexShrink = value;
  @override
  set aspectRatio(double value) => _generalStyle.aspectRatio = value;
  @override
  set flex(double value) => _generalStyle.flex = value;
  @override
  set gap(double value) => _edit.gap = value;
  @override
  set flexDirection(LayoutFlexDirection value) =>
      (value == .column ? _edit : _generalStyle).flexDirection = YogaFlexDirection.values.byName(
        value.name,
      );
  @override
  set flexWrap(LayoutWrap value) => _generalStyle.flexWrap = YogaWrap.values.byName(value.name);
  @override
  set alignItems(LayoutAlign value) =>
      (value == .stretch ? _edit : _generalStyle).alignItems = YogaAlign.values.byName(value.name);
  @override
  set alignSelf(LayoutAlign value) => _generalStyle.alignSelf = YogaAlign.values.byName(value.name);
  @override
  set alignContent(LayoutAlign value) =>
      _generalStyle.alignContent = YogaAlign.values.byName(value.name);
  @override
  set justifyContent(LayoutJustify value) =>
      _generalStyle.justifyContent = YogaJustify.values.byName(value.name);
  @override
  set direction(LayoutDirection value) =>
      _generalStyle.direction = YogaDirection.values.byName(value.name);
  @override
  set display(LayoutDisplay value) => _generalStyle.display = YogaDisplay.values.byName(value.name);
  @override
  void setMargin(LayoutEdge edge, double value) =>
      _fixedInset(value).setMargin(YogaEdge.values.byName(edge.name), value);
  @override
  void setMarginPercent(LayoutEdge edge, double value) =>
      _generalStyle.setMarginPercent(YogaEdge.values.byName(edge.name), value);
  @override
  void setPadding(LayoutEdge edge, double value) {
    _fixedInset(value).setPadding(YogaEdge.values.byName(edge.name), value);
    // Twice the largest inset bounds the minimum width imposed by padding,
    // even when logical edges override horizontal or all-edge values.
    _paddingBound = math.max(_paddingBound, 2 * value);
  }

  @override
  void setPaddingPercent(LayoutEdge edge, double value) =>
      _generalStyle.setPaddingPercent(YogaEdge.values.byName(edge.name), value);
  @override
  void setGap(LayoutGutter edge, double value) =>
      _edit.setGap(YogaGutter.values.byName(edge.name), value);
  @override
  void setGapPercent(LayoutGutter edge, double value) =>
      _generalStyle.setGapPercent(YogaGutter.values.byName(edge.name), value);
}

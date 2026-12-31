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
  YogaNode get yoga => (this as _YogaNode).node;
}

final class _YogaNode implements LayoutNode {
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

  @override
  List<LayoutStyle> get children => UnmodifiableListView(_children);
  @override
  ViewFrame get frame => node.layout;
  @override
  bool get isDisposed => node.isDisposed;

  @override
  void addChild(_YogaNode child) {
    node.addChild(child.node);
    child._parent = this;
    _children.add(child);
  }

  @override
  void dispose() {
    _parent?._children.remove(this);
    _parent = null;
    node.dispose();
  }

  @override
  void markDirty({void Function()? relayout}) {
    // A constrained leaf that Yoga never measured has no intrinsic size in
    // the cache. New constraints can still measure its current text later.
    if (!_measured && relayout != null && _applied != null) {
      var root = this;
      while (root._parent != null) {
        root = root._parent!;
      }
      if (!root.node.isDirty && !root.node.hasNewLayout) return;
    }
    node.markDirty();
    relayout?.call();
  }

  @override
  void layout(double width, double height) {
    final size = (width: width, height: height);
    if (_viewport == size && !node.isDirty && !node.hasNewLayout) return;
    node.calculateLayout(width: width, height: height);
    _apply();
    _viewport = size;
  }

  void _apply() {
    // Check layout flags only where they can prune a subtree. On leaves,
    // reading and clearing the flag adds two bridge calls per resize.
    if (!_leaf && _applied != null && !node.hasNewLayout) return;
    final next = frame;
    if (_applied != next) {
      view.frame = next;
      _applied = next;
    }
    if (_leaf) return;
    if (next.width != 0 || next.height != 0) {
      for (final child in _children) {
        child._apply();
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

  @override
  set width(double value) => node.width = value;
  @override
  set widthPercent(double value) => node.widthPercent = value;
  @override
  void setWidthAuto() => node.setWidthAuto();
  @override
  set height(double value) => node.height = value;
  @override
  set heightPercent(double value) => node.heightPercent = value;
  @override
  void setHeightAuto() => node.setHeightAuto();
  @override
  set flexBasis(double value) => node.flexBasis = value;
  @override
  set flexBasisPercent(double value) => node.flexBasisPercent = value;
  @override
  void setFlexBasisAuto() => node.setFlexBasisAuto();
  @override
  set minWidth(double value) => node.minWidth = value;
  @override
  set minWidthPercent(double value) => node.minWidthPercent = value;
  @override
  set minHeight(double value) => node.minHeight = value;
  @override
  set minHeightPercent(double value) => node.minHeightPercent = value;
  @override
  set maxWidth(double value) => node.maxWidth = value;
  @override
  set maxWidthPercent(double value) => node.maxWidthPercent = value;
  @override
  set maxHeight(double value) => node.maxHeight = value;
  @override
  set maxHeightPercent(double value) => node.maxHeightPercent = value;
  @override
  set flexGrow(double value) => node.flexGrow = value;
  @override
  set flexShrink(double value) => node.flexShrink = value;
  @override
  set aspectRatio(double value) => node.aspectRatio = value;
  @override
  set flex(double value) => node.flex = value;
  @override
  set gap(double value) => node.gap = value;
  @override
  set flexDirection(LayoutFlexDirection value) =>
      node.flexDirection = YogaFlexDirection.values.byName(value.name);
  @override
  set flexWrap(LayoutWrap value) => node.flexWrap = YogaWrap.values.byName(value.name);
  @override
  set alignItems(LayoutAlign value) => node.alignItems = YogaAlign.values.byName(value.name);
  @override
  set alignSelf(LayoutAlign value) => node.alignSelf = YogaAlign.values.byName(value.name);
  @override
  set alignContent(LayoutAlign value) => node.alignContent = YogaAlign.values.byName(value.name);
  @override
  set justifyContent(LayoutJustify value) =>
      node.justifyContent = YogaJustify.values.byName(value.name);
  @override
  set direction(LayoutDirection value) => node.direction = YogaDirection.values.byName(value.name);
  @override
  set display(LayoutDisplay value) => node.display = YogaDisplay.values.byName(value.name);
  @override
  void setMargin(LayoutEdge edge, double value) =>
      node.setMargin(YogaEdge.values.byName(edge.name), value);
  @override
  void setMarginPercent(LayoutEdge edge, double value) =>
      node.setMarginPercent(YogaEdge.values.byName(edge.name), value);
  @override
  void setPadding(LayoutEdge edge, double value) =>
      node.setPadding(YogaEdge.values.byName(edge.name), value);
  @override
  void setPaddingPercent(LayoutEdge edge, double value) =>
      node.setPaddingPercent(YogaEdge.values.byName(edge.name), value);
  @override
  void setGap(LayoutGutter edge, double value) =>
      node.setGap(YogaGutter.values.byName(edge.name), value);
  @override
  void setGapPercent(LayoutGutter edge, double value) =>
      node.setGapPercent(YogaGutter.values.byName(edge.name), value);
}

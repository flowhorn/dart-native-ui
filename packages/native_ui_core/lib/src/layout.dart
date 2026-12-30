part of '../tree.dart';

/// Creates layout state for a tree. The same engine is retained across rebuilds.
abstract interface class LayoutEngine {
  LayoutNode createNode(NativeView view, {required bool leaf});
}

enum LayoutFlexDirection { column, columnReverse, row, rowReverse }

enum LayoutWrap { noWrap, wrap, wrapReverse }

enum LayoutAlign {
  auto,
  flexStart,
  center,
  flexEnd,
  stretch,
  baseline,
  spaceBetween,
  spaceAround,
  spaceEvenly,
}

enum LayoutJustify { flexStart, center, flexEnd, spaceBetween, spaceAround, spaceEvenly }

enum LayoutEdge { left, top, right, bottom, start, end, horizontal, vertical, all }

enum LayoutGutter { column, row, all }

enum LayoutDisplay { flex, none }

enum LayoutDirection { inherit, ltr, rtl }

/// Styles shared by retained views and Flutter widgets, in logical pixels.
/// Percentages use 0–100. Call relayout on the tree after a batch of edits.
abstract interface class LayoutStyle {
  bool get isDisposed;
  List<LayoutStyle> get children;
  set width(double value);
  set widthPercent(double value);
  void setWidthAuto();
  set height(double value);
  set heightPercent(double value);
  void setHeightAuto();
  set flexBasis(double value);
  set flexBasisPercent(double value);
  void setFlexBasisAuto();
  set minWidth(double value);
  set minWidthPercent(double value);
  set minHeight(double value);
  set minHeightPercent(double value);
  set maxWidth(double value);
  set maxWidthPercent(double value);
  set maxHeight(double value);
  set maxHeightPercent(double value);
  set flexGrow(double value);
  set flexShrink(double value);
  set aspectRatio(double value);
  set flex(double value);
  set gap(double value);
  set flexDirection(LayoutFlexDirection value);
  set flexWrap(LayoutWrap value);
  set alignItems(LayoutAlign value);
  set alignSelf(LayoutAlign value);
  set alignContent(LayoutAlign value);
  set justifyContent(LayoutJustify value);
  set direction(LayoutDirection value);
  set display(LayoutDisplay value);
  void setMargin(LayoutEdge edge, double value);
  void setMarginPercent(LayoutEdge edge, double value);
  void setPadding(LayoutEdge edge, double value);
  void setPaddingPercent(LayoutEdge edge, double value);
  void setGap(LayoutGutter edge, double value);
  void setGapPercent(LayoutGutter edge, double value);
}

/// Host-side lifecycle. Flutter can schedule a constraints pass while an
/// immediate-mode backend may compute and apply every frame synchronously.
abstract interface class LayoutNode implements LayoutStyle {
  ViewFrame get frame;
  void addChild(covariant LayoutNode child);

  /// Invalidate a leaf. Eager engines call [relayout] for immediate edits.
  /// Widget hosts can let their normal layout pass propagate size changes.
  void markDirty({void Function()? relayout});
  void layout(double width, double height);
  void dispose();
}

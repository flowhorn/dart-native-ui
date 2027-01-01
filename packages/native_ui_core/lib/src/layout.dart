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

/// Layout engines with an independent child list keep it in view order.
abstract interface class ReorderableLayout implements LayoutNode {
  void moveChild(int from, int to);
}

/// Available space in logical points. Flutter can leave an axis unbounded.
typedef LayoutConstraints = ({double maxWidth, double maxHeight});

typedef NativeLayoutBuilder = void Function(LayoutContext context, LayoutConstraints constraints);

/// Optional layout engine capability. The callback returns the minimum content
/// height for a scrollable root. A nested builder lays out its own contents.
abstract interface class LayoutBuilderNode implements LayoutNode {
  void setLayoutBuilder(double Function(LayoutConstraints) resolve);
}

/// A retained scope for one responsive builder. Create controls once and
/// change their layout styles as the available space changes.
final class LayoutContext {
  LayoutContext._(this.element, this._builder) : _pendingEdits = element._root._restoring;
  _Edits? _pendingEdits;
  final NativeElement element;
  final NativeLayoutBuilder _builder;
  LayoutStyle get style => element.style;
  final _containers = <Object, NativeElement>{};

  /// Get the same child on each pass. Use distinct keys for sibling panels.
  /// [build] runs once per child, including when a hot reload creates a new tree.
  NativeElement container({Object key = 0, void Function(NativeElement)? build}) {
    final current = _containers[key];
    if (current != null && !current.isDisposed) return current;
    final child = element.container();
    try {
      build?.call(child);
      return _containers[key] = child;
    } catch (_) {
      child.dispose();
      rethrow;
    }
  }

  /// Request a taller content area from a scrolling host. Resets on each pass.
  double minHeight = 0;

  double _resolve(LayoutConstraints constraints) {
    minHeight = 0;
    final root = element._root;
    final previous = root._restoring;
    root._restoring ??= _pendingEdits;
    try {
      _builder(this, constraints);
      _pendingEdits = null;
    } finally {
      root._restoring = previous;
    }
    if (!minHeight.isFinite || minHeight < 0 || (minHeight != 0 && element._parent != null)) {
      throw ArgumentError('Only a root can request a finite non-negative content height');
    }
    return minHeight;
  }
}

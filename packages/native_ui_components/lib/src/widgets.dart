part of '../native_ui_components.dart';

sealed class _NativeWidget extends Widget {
  const _NativeWidget({super.key});
  ui.NativeElement _create(_Element element);
  bool _compatible(_NativeWidget old) => true;
  void _patch(_Element element, _NativeWidget old) {}
}

final class Text extends _NativeWidget {
  const Text(this.data, {super.key, this.fontSize = 14});
  final String data;
  final double fontSize;

  @override
  ui.NativeElement _create(_Element element) {
    element.lastInput = data;
    return element.container.label(data, fontSize: fontSize);
  }

  @override
  bool _compatible(covariant Text old) => fontSize == old.fontSize;
  @override
  void _patch(_Element element, covariant Text old) => _setText(element, data);

  static void _setText(_Element element, String value) {
    if (element.lastInput == value) return;
    element.native!.text = value;
    element.lastInput = value;
  }
}

final class Button extends _NativeWidget {
  const Button(this.title, {super.key, required this.onPressed});
  final String title;
  final void Function() onPressed;

  @override
  ui.NativeElement _create(_Element element) => element.container.button(
    title,
    onPressed: () {
      if (element.mounted) (element.widget as Button).onPressed();
    },
  );
  @override
  void _patch(_Element element, covariant Button old) {
    if (title != old.title) element.native!.text = title;
  }
}

/// A flex box with optional dimensions in points or percentages (0–100).
base class Container extends _NativeWidget {
  const Container({
    super.key,
    this.child,
    List<Widget>? children,
    this.direction = .column,
    this.gap = 0,
    this.padding = 0,
    this.mainAxisAlignment = .flexStart,
    this.crossAxisAlignment = .stretch,
    this.width,
    this.height,
    this.widthPercent,
    this.heightPercent,
    this.flex = 0,
    this.glassRadius,
  }) : children = children ?? const [],
       assert(child == null || children == null),
       assert(width == null || widthPercent == null),
       assert(height == null || heightPercent == null);

  final Widget? child;
  final List<Widget> children;
  final ui.LayoutFlexDirection direction;
  final ui.LayoutAlign crossAxisAlignment;
  final ui.LayoutJustify mainAxisAlignment;
  final double padding, gap, flex;
  final double? width, height, widthPercent, heightPercent, glassRadius;

  @override
  ui.NativeElement _create(_Element element) {
    final box = glassRadius == null
        ? element.container.container()
        : element.container.glass(cornerRadius: glassRadius!);
    try {
      _style(box.style, null);
      return box;
    } catch (_) {
      box.dispose();
      rethrow;
    }
  }

  @override
  bool _compatible(covariant Container old) => glassRadius == old.glassRadius;

  @override
  void _patch(_Element element, covariant Container old) {
    if (_style(element.native!.style, old)) element.tree._dirty = true;
  }

  bool _style(ui.LayoutStyle style, Container? old) {
    var changed = false;
    if (direction != (old?.direction ?? ui.LayoutFlexDirection.column)) {
      style.flexDirection = direction;
      changed = true;
    }
    if (gap != (old?.gap ?? 0)) {
      style.gap = gap;
      changed = true;
    }
    if (padding != (old?.padding ?? 0)) {
      style.setPadding(.all, padding);
      changed = true;
    }
    if (mainAxisAlignment != (old?.mainAxisAlignment ?? ui.LayoutJustify.flexStart)) {
      style.justifyContent = mainAxisAlignment;
      changed = true;
    }
    if (crossAxisAlignment != (old?.crossAxisAlignment ?? ui.LayoutAlign.stretch)) {
      style.alignItems = crossAxisAlignment;
      changed = true;
    }
    if (flex != (old?.flex ?? 0)) {
      style.flexGrow = flex;
      if (flex == 0) {
        style.setFlexBasisAuto();
      } else {
        style.flexBasis = 0;
      }
      changed = true;
    }
    if (width != old?.width || widthPercent != old?.widthPercent) {
      if (width != null) {
        style.width = width!;
      } else if (widthPercent != null) {
        style.widthPercent = widthPercent!;
      } else {
        style.setWidthAuto();
      }
      changed = true;
    }
    if (height != old?.height || heightPercent != old?.heightPercent) {
      if (height != null) {
        style.height = height!;
      } else if (heightPercent != null) {
        style.heightPercent = heightPercent!;
      } else {
        style.setHeightAuto();
      }
      changed = true;
    }
    return changed;
  }
}

final class Column extends Container {
  const Column({
    super.key,
    super.children,
    super.gap,
    super.padding,
    super.flex,
    super.mainAxisAlignment,
    super.crossAxisAlignment,
    super.width,
    super.height,
    super.widthPercent,
    super.heightPercent,
  });
}

final class Row extends Container {
  const Row({
    super.key,
    super.children,
    super.gap,
    super.padding,
    super.flex,
    super.mainAxisAlignment,
    super.crossAxisAlignment = .center,
    super.width,
    super.height,
    super.widthPercent,
    super.heightPercent,
  }) : super(direction: .row);
}

final class SizedBox extends Container {
  const SizedBox({super.key, super.child, super.width, super.height});
}

final class Padding extends Container {
  const Padding({super.key, required super.padding, required super.child});
}

final class Expanded extends Container {
  const Expanded({super.key, super.flex = 1, required super.child});
}

/// The parent supplies the available space. Descendants can change with the
/// breakpoint without re-creating compatible, keyed children.
final class LayoutBuilder extends Container {
  const LayoutBuilder({super.key, required this.builder, super.width, super.height, super.flex});
  final Widget Function(BuildContext context, ui.LayoutConstraints constraints) builder;

  @override
  ui.NativeElement _create(_Element element) {
    final box = super._create(element);
    try {
      box.layoutBuilder((_, bounds) {
        if (!element.mounted || element.constraints == bounds) return;
        element.constraints = bounds;
        element.tree._run(element.build, inLayout: true);
      });
      return box;
    } catch (_) {
      box.dispose();
      rethrow;
    }
  }
}

/// Optional building blocks for widget renderers. Only the Flutter widgets
/// layer is needed, even when two renderers share a live text editor.
library;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'native_ui_flutter.dart' as ui;

/// Common label, container and control measurement for Yoga-backed renderers.
abstract class ControlRenderer extends ui.FlutterRenderer {
  const ControlRenderer();

  TextStyle labelStyle(ui.FlutterLabel node) => TextStyle(fontSize: node.fontSize, height: 1.35);

  Decoration? decoration(ui.FlutterContainer node) => node.glassRadius == null
      ? null
      : BoxDecoration(
          color: const Color(0x15808080),
          borderRadius: BorderRadius.circular(node.glassRadius!),
        );

  Size measureControl(ui.FlutterControl<Object?> control) {
    return switch (control.spec) {
      ui.Toggle() => const Size(54, 34),
      ui.Checkbox() => const Size.square(28),
      ui.ActivityIndicator() => const Size.square(22),
      ui.ProgressBar() || ui.LevelIndicator() => const Size(150, 8),
      ui.Stepper() => const Size(76, 34),
      ui.Rating() => const Size(142, 32),
      ui.ColorWell() => const Size(54, 32),
      ui.SymbolImage() => const Size.square(24),
      ui.DisclosureButton() || ui.IconButton() => const Size.square(34),
      ui.MenuButton() || ui.ToggleButton() => const Size(100, 34),
      ui.RadioGroup(:final items) => Size(110, items.length * 28),
      ui.SegmentedControl(:final items) => Size(items.length * 74, 34),
      ui.ActionButton(initial: final title, :final symbol) => Size(
        34 + title.length * 7.7 + (symbol == null ? 0 : 24),
        35,
      ),
      ui.ListBox() || ui.Sidebar() => const Size(210, 240),
      ui.Calendar() => const Size(290, 295),
      ui.DateTimePicker() => const Size(200, 36),
      ui.DatePicker() => const Size(148, 36),
      ui.TimePicker() => const Size(114, 36),
      ui.SelectableText() => const Size(170, 24),
      ui.TextArea() => const Size(190, 72),
      _ => const Size(160, 36),
    };
  }

  Widget buildControl(BuildContext context, ui.FlutterControl<Object?> node);

  @override
  Size measure(ui.FlutterNode node) {
    if (node is ui.FlutterContainer) return Size.zero;
    if (node is ui.FlutterLabel) {
      final painter = TextPainter(
        text: TextSpan(text: node.text, style: labelStyle(node)),
        textDirection: TextDirection.ltr,
      )..layout();
      final size = Size(painter.width.ceilToDouble() + 5, painter.height.ceilToDouble() + 2);
      painter.dispose();
      return size;
    }
    return measureControl(node as ui.FlutterControl<Object?>);
  }

  @override
  Widget build(BuildContext context, ui.FlutterNode node, Widget? children) {
    switch (node) {
      case ui.FlutterContainer():
        final style = decoration(node);
        return style == null ? children! : DecoratedBox(decoration: style, child: children);
      case ui.FlutterLabel():
        return Align(
          alignment: Alignment.centerLeft,
          child: Text(
            node.text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: labelStyle(node),
          ),
        );
      case ui.FlutterControl():
        return buildControl(context, node);
    }
  }
}

/// A renderer can replace the field widget while retaining the controller,
/// focus node and selection by keeping this widget in the same slot.
class ControlEditor extends StatefulWidget {
  const ControlEditor({super.key, required this.node, required this.builder});
  final ui.FlutterControl<Object?> node;
  final Widget Function(BuildContext, ControlEditorState) builder;

  @override
  ControlEditorState createState() => ControlEditorState();
}

class ControlEditorState extends State<ControlEditor> {
  final focus = FocusNode();
  late final controller = TextEditingController(text: widget.node.value as String);
  @override
  void didUpdateWidget(ControlEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = widget.node.value as String;
    if (controller.text != text) controller.text = text;
  }

  @override
  void dispose() {
    controller.dispose();
    focus.dispose();
    super.dispose();
  }

  ui.Control<Object?> get spec => widget.node.spec;
  bool get multiline => spec is ui.TextArea;

  List<String>? get autofillHints {
    final field = spec;
    final hint = field is ui.Field ? field.purpose : null;
    return hint == null
        ? null
        : [
            switch (hint) {
              'phone' => AutofillHints.telephoneNumber,
              'code' => AutofillHints.oneTimeCode,
              'postal' => AutofillHints.postalCode,
              'url' => AutofillHints.url,
              _ => hint,
            },
          ];
  }

  TextInputType get keyboardType => switch (spec) {
    ui.EmailField() => TextInputType.emailAddress,
    ui.PhoneField() => TextInputType.phone,
    ui.UrlField() => TextInputType.url,
    ui.IntegerField() || ui.OneTimeCodeField() => TextInputType.number,
    ui.DecimalField() => const TextInputType.numberWithOptions(decimal: true, signed: true),
    ui.TextArea() => TextInputType.multiline,
    _ => TextInputType.text,
  };
  List<TextInputFormatter> get formatters => <TextInputFormatter>[
    if (spec is ui.IntegerField || spec is ui.DecimalField)
      TextInputFormatter.withFunction((old, next) {
        final format = spec is ui.IntegerField
            ? RegExp(r'^-?[0-9]*$')
            : RegExp(r'^-?[0-9]*[.,]?[0-9]*$');
        return format.hasMatch(next.text) ? next : old;
      }),
  ];

  @override
  Widget build(BuildContext context) => widget.builder(context, this);
}

/// Keep sub-minute precision and the original time zone on picker edits.
DateTime combineDateTime(DateTime old, DateTime day, int hour, int minute) {
  final make = old.isUtc ? DateTime.utc : DateTime.new;
  return make(
    day.year,
    day.month,
    day.day,
    hour,
    minute,
    old.second,
    old.millisecond,
    old.microsecond,
  );
}

/// A button label with an optional leading symbol that fits its Yoga frame.
Widget actionLabel(String name, IconData? icon) => FittedBox(
  fit: BoxFit.scaleDown,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ...[Icon(icon, size: 17), const SizedBox(width: 6)],
      Text(name),
    ],
  ),
);

Widget stepperButtons(
  ui.FlutterControl<Object?> node,
  ui.Stepper spec,
  Widget Function(bool increment, VoidCallback? tap) button,
) {
  final value = node.value as double;
  void step(double delta) => node.edit((value + delta).clamp(spec.min, spec.max).toDouble());
  return Row(
    children: [
      Expanded(child: button(false, value > spec.min ? () => step(-spec.step) : null)),
      Expanded(child: button(true, value < spec.max ? () => step(spec.step) : null)),
    ],
  );
}

Widget ratingButtons(
  ui.FlutterControl<Object?> node,
  Widget Function(int stars, bool filled, VoidCallback tap) button,
) {
  final value = node.value as int;
  return Row(
    children: [
      for (var i = 1; i <= 5; i++)
        Expanded(child: button(i, i <= value, () => node.edit(i == value ? 0 : i))),
    ],
  );
}

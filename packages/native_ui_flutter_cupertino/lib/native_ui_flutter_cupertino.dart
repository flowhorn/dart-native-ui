/// Flutter Cupertino widgets for native_ui builders.
library;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_flutter/renderer_support.dart';

part 'src/pickers.dart';

/// Use with a [ui.NativeUiHost] inside a CupertinoApp.
class CupertinoRenderer extends ControlRenderer {
  const CupertinoRenderer();

  @override
  Size measureControl(ui.FlutterControl<Object?> control) => switch (control.spec) {
    ui.Toggle() => const Size(51, 31),
    ui.ProgressBar() || ui.LevelIndicator() => const Size(150, 5),
    _ => super.measureControl(control),
  };

  @override
  Widget buildControl(BuildContext context, ui.FlutterControl<Object?> node) {
    final value = node.value;
    final spec = node.spec;
    final accent = CupertinoTheme.of(context).primaryColor;
    Widget action(
      String name,
      VoidCallback? tap, {
      bool filled = false,
      IconData? icon,
      bool plain = false,
    }) {
      final text = actionLabel(name, icon);
      return CupertinoButton(
        minimumSize: Size.zero,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        borderRadius: BorderRadius.circular(9),
        color: filled
            ? CupertinoColors.activeBlue
            : plain
            ? null
            : CupertinoColors.systemGrey6,
        foregroundColor: filled ? CupertinoColors.white : CupertinoColors.activeBlue,
        onPressed: tap,
        child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 15), child: text),
      );
    }

    Widget iconButton(IconData icon, String name, VoidCallback? tap, {Color? color}) => Semantics(
      label: name,
      child: CupertinoButton(
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        onPressed: tap,
        child: Icon(icon, size: 20, color: color),
      ),
    );
    switch (spec) {
      case ui.Toggle():
        return CupertinoSwitch(value: value as bool, onChanged: node.edit);
      case ui.Checkbox():
        return CupertinoCheckbox(value: value as bool, onChanged: (v) => node.edit(v!));
      case ui.Slider():
        return CupertinoSlider(
          value: value as double,
          min: spec.min,
          max: spec.max,
          onChanged: node.edit,
        );
      case ui.DiscreteSlider():
        return CupertinoSlider(
          value: (value as int).toDouble(),
          max: spec.divisions.toDouble(),
          divisions: spec.divisions,
          onChanged: (v) => node.edit(v.round()),
        );
      case ui.LevelIndicator() || ui.ProgressBar():
        return Semantics(
          value: '${((value as double) * 100).round()}%',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: ColoredBox(
              color: CupertinoColors.systemGrey5,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: ColoredBox(
                  color: spec is ui.LevelIndicator && value > 0.8
                      ? CupertinoColors.systemOrange
                      : CupertinoColors.activeBlue,
                ),
              ),
            ),
          ),
        );
      case ui.ActivityIndicator():
        return value == true ? const CupertinoActivityIndicator() : const SizedBox.shrink();

      case ui.Stepper():
        return stepperButtons(
          node,
          spec,
          (increment, tap) => iconButton(
            increment ? CupertinoIcons.plus : CupertinoIcons.minus,
            increment ? 'Increment' : 'Decrement',
            tap,
          ),
        );
      case ui.Rating():
        return ratingButtons(
          node,
          (stars, filled, tap) => iconButton(
            filled ? CupertinoIcons.star_fill : CupertinoIcons.star,
            '$stars stars',
            tap,
            color: filled ? CupertinoColors.systemOrange : CupertinoColors.systemGrey,
          ),
        );
      case ui.Field() || ui.TextArea():
        return ControlEditor(
          node: node,
          builder: (context, editor) {
            final multi = editor.multiline;
            return CupertinoTextField(
              controller: editor.controller,
              focusNode: editor.focus,
              placeholder: spec is ui.Field ? spec.placeholder : 'Notes',
              obscureText: spec is ui.SecureField,
              onChanged: node.edit,
              maxLines: multi ? null : 1,
              expands: multi,
              style: const TextStyle(fontSize: 15),
              autofillHints: editor.autofillHints,
              keyboardType: editor.keyboardType,
              inputFormatters: editor.formatters,
              clearButtonMode: spec is ui.SearchField
                  ? OverlayVisibilityMode.editing
                  : OverlayVisibilityMode.never,
              suffix: spec is ui.ComboBox
                  ? CupertinoButton(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      onPressed: () => _actionSheet(
                        context,
                        spec.items,
                        (index) => node.edit(spec.items[index]),
                      ),
                      child: const Icon(CupertinoIcons.chevron_down, size: 18),
                    )
                  : null,
            );
          },
        );
      case ui.SymbolImage():
        return FittedBox(
          child: Icon(_icon(value as String), color: accent, semanticLabel: value),
        );
      case ui.IconButton():
        return iconButton(_icon(value as String), spec.label, node.activate);
      case ui.ActionButton():
        return action(
          value as String,
          node.activate,
          filled: spec.style == ui.ButtonStyle.filled,
          plain: spec.style == ui.ButtonStyle.plain,
          icon: spec.symbol == null ? null : _icon(spec.symbol!),
        );
      case ui.ToggleButton():
        return action(spec.title, () => node.edit(!value), filled: value as bool);
      case ui.DisclosureButton():
        return iconButton(
          (value as bool) ? CupertinoIcons.chevron_down : CupertinoIcons.chevron_right,
          'Show details',
          () => node.edit(!value),
        );
      case ui.NavigationBar():
        return Row(
          children: [
            if (spec.onChanged != null)
              action('Back', node.activate, icon: CupertinoIcons.chevron_back, plain: true),
            Expanded(
              child: Text(value as String, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        );
      case ui.SelectableText():
        return ControlEditor(
          node: node,
          builder: (context, editor) => CupertinoTextField(
            controller: editor.controller,
            focusNode: editor.focus,
            readOnly: true,
            decoration: null,
            padding: EdgeInsets.zero,
            style: const TextStyle(fontSize: 12),
          ),
        );
      case ui.ColorWell():
        return CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          color: Color(0xff000000 | (value as int)),
          onPressed: () => _cupertinoColor(context, node),
          child: Semantics(label: 'Choose color'),
        );
      case ui.Calendar():
        return _InlineDate(node);
      case ui.TemporalControl():
        final date = value as DateTime;
        final label = [
          if (spec is! ui.TimePicker) date.toIso8601String().substring(0, 10),
          if (spec is! ui.DatePicker) _time(context, date),
        ].join('  ');
        return action(
          label,
          () => _pick(context, node),
          icon: spec is ui.TimePicker ? CupertinoIcons.clock : CupertinoIcons.calendar,
        );
      case ui.ListBox(:final items) || ui.Sidebar(:final items):
        return _cupertinoList(node, items);
      case ui.RadioGroup():
        return RadioGroup<int>(
          groupValue: value as int,
          onChanged: (v) => node.edit(v!),
          child: Column(
            children: [
              for (final (index, item) in spec.items.indexed)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => node.edit(index),
                    child: Row(
                      children: [
                        CupertinoRadio<int>(value: index),
                        Flexible(
                          child: FittedBox(fit: BoxFit.scaleDown, child: Text(item)),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      case ui.MenuButton():
        return action('${spec.title}  ▾', () => _actionSheet(context, spec.items, node.edit));
      case ui.Picker():
        return action(
          '${spec.items[value as int]}  ▾',
          () => _cupertinoPicker(context, node, spec),
        );
      case ui.TabBar() || ui.SegmentedControl() || ui.PageControl():
        final items = spec is ui.PageControl
            ? List.generate(spec.pages, (i) => '${i + 1}')
            : (spec as ui.Choice).items;
        if (items.length == 1) return action(items.single, () => node.edit(0), filled: true);
        return CupertinoSlidingSegmentedControl<int>(
          groupValue: value as int,
          onValueChanged: (v) {
            if (v != null) node.edit(v);
          },
          children: {
            for (final (i, item) in items.indexed)
              i: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(item, style: const TextStyle(fontSize: 13)),
              ),
          },
        );
    }
  }
}

String _time(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toString();
  final format = MediaQuery.alwaysUse24HourFormatOf(context)
      ? DateFormat.Hm(locale)
      : DateFormat.jm(locale);
  return format.format(date);
}

IconData _icon(String name) => switch (name) {
  'moon.stars.fill' => CupertinoIcons.moon_stars_fill,
  'heart.fill' || 'heart' => CupertinoIcons.heart_fill,
  'leaf.fill' => CupertinoIcons.leaf_arrow_circlepath,
  'mountain.2.fill' => CupertinoIcons.photo_fill,
  'sun.max.fill' => CupertinoIcons.sun_max_fill,
  'paperplane.fill' => CupertinoIcons.paperplane_fill,
  'waveform.path.ecg' => CupertinoIcons.waveform_path_ecg,
  'slider.horizontal.3' => CupertinoIcons.slider_horizontal_3,
  'checklist' => CupertinoIcons.checkmark_square,
  'person.crop.circle' => CupertinoIcons.person_crop_circle,
  'text.cursor' => CupertinoIcons.text_cursor,
  'arrow.right' => CupertinoIcons.arrow_right,
  'arrow.up.right' => CupertinoIcons.arrow_up_right,
  'doc.on.doc' => CupertinoIcons.doc_on_doc,
  'folder.fill' => CupertinoIcons.folder_fill,
  'books.vertical.fill' => CupertinoIcons.book_fill,
  'tray.fill' => CupertinoIcons.tray_fill,
  'bookmark.fill' => CupertinoIcons.bookmark_fill,
  'chevron.left.forwardslash.chevron.right' => CupertinoIcons.chevron_left_slash_chevron_right,
  'calendar' => CupertinoIcons.calendar,
  'list.bullet' => CupertinoIcons.list_bullet,
  'square.stack.3d.up' => CupertinoIcons.square_stack_3d_up,
  'square.grid.2x2.fill' => CupertinoIcons.square_grid_2x2_fill,
  _ => CupertinoIcons.doc_text,
};

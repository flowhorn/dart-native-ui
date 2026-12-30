/// Flutter Material widgets for native_ui builders.
library;

import 'package:material_ui/material_ui.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_flutter/renderer_support.dart';

part 'src/pickers.dart';

/// Use with a [ui.NativeUiHost] inside a MaterialApp.
class MaterialRenderer extends ControlRenderer {
  const MaterialRenderer();

  @override
  Widget buildControl(BuildContext context, ui.FlutterControl<Object?> node) {
    final value = node.value;
    final spec = node.spec;
    final colors = Theme.of(context).colorScheme;
    final accent = colors.primary;
    Widget action(
      String name,
      VoidCallback? tap, {
      bool filled = false,
      IconData? icon,
      bool plain = false,
    }) {
      final text = actionLabel(name, icon);
      return TextButton(
        style: TextButton.styleFrom(
          backgroundColor: filled ? accent : null,
          foregroundColor: filled ? colors.onPrimary : accent,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: plain || filled ? BorderSide.none : BorderSide(color: colors.outlineVariant),
          ),
        ),
        onPressed: tap,
        child: text,
      );
    }

    Widget iconButton(IconData icon, String name, VoidCallback? tap, {Color? color}) => IconButton(
      tooltip: name,
      padding: EdgeInsets.zero,
      icon: Icon(icon, size: 20, color: color),
      onPressed: tap,
    );
    switch (spec) {
      case ui.Toggle():
        return Switch(value: value as bool, onChanged: node.edit);
      case ui.Checkbox():
        return Checkbox(value: value as bool, onChanged: (v) => node.edit(v!));
      case ui.Slider():
        return Slider(value: value as double, min: spec.min, max: spec.max, onChanged: node.edit);
      case ui.DiscreteSlider():
        return Slider(
          value: (value as int).toDouble(),
          max: spec.divisions.toDouble(),
          divisions: spec.divisions,
          onChanged: (v) => node.edit(v.round()),
        );
      case ui.LevelIndicator() || ui.ProgressBar():
        return LinearProgressIndicator(
          value: value as double,
          borderRadius: BorderRadius.circular(6),
          color: spec is ui.LevelIndicator && value > 0.8 ? Colors.orange : accent,
          backgroundColor: colors.primaryContainer,
        );
      case ui.ActivityIndicator():
        return value == true
            ? const CircularProgressIndicator(strokeWidth: 2)
            : const SizedBox.shrink();

      case ui.Stepper():
        return stepperButtons(
          node,
          spec,
          (increment, tap) => iconButton(
            increment ? Icons.add : Icons.remove,
            increment ? 'Increment' : 'Decrement',
            tap,
          ),
        );
      case ui.Rating():
        return ratingButtons(
          node,
          (stars, filled, tap) => iconButton(
            filled ? Icons.star : Icons.star_border,
            '$stars stars',
            tap,
            color: filled ? Colors.amber.shade700 : colors.onSurfaceVariant,
          ),
        );
      case ui.Field() || ui.TextArea():
        return ControlEditor(
          node: node,
          builder: (context, editor) {
            final multi = editor.multiline;
            return TextField(
              controller: editor.controller,
              obscureText: spec is ui.SecureField,
              onChanged: node.edit,
              maxLines: multi ? null : 1,
              expands: multi,
              style: const TextStyle(fontSize: 14),
              focusNode: editor.focus,
              autofillHints: editor.autofillHints,
              keyboardType: editor.keyboardType,
              inputFormatters: editor.formatters,
              decoration: InputDecoration(
                isDense: true,
                hintText: spec is ui.Field ? spec.placeholder : 'Notes',
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colors.outlineVariant),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                suffixIcon: spec is ui.ComboBox
                    ? PopupMenuButton<String>(
                        icon: const Icon(Icons.expand_more),
                        onSelected: node.edit,
                        itemBuilder: (_) => [
                          for (final item in spec.items)
                            PopupMenuItem(value: item, child: Text(item)),
                        ],
                      )
                    : null,
              ),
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
          (value as bool) ? Icons.expand_more : Icons.chevron_right,
          'Show details',
          () => node.edit(!value),
        );
      case ui.NavigationBar():
        return Row(
          children: [
            if (spec.onChanged != null)
              action('Back', node.activate, icon: Icons.arrow_back, plain: true),
            Expanded(
              child: Text(value as String, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        );
      case ui.SelectableText():
        return SelectableText(value as String, maxLines: 1, style: const TextStyle(fontSize: 12));
      case ui.ColorWell():
        return FilledButton(
          onPressed: () => _chooseColor(context, node),
          style: FilledButton.styleFrom(backgroundColor: Color(0xff000000 | (value as int))),
          child: Semantics(label: 'Choose color'),
        );
      case ui.Calendar():
        return FittedBox(
          child: SizedBox(
            width: 350,
            height: 352,
            child: CalendarDatePicker(
              key: ValueKey(value),
              initialDate: value as DateTime,
              firstDate: DateTime(1),
              lastDate: DateTime(9999, 12, 31),
              onDateChanged: (day) =>
                  node.edit(combineDateTime(value, day, value.hour, value.minute)),
            ),
          ),
        );
      case ui.TemporalControl():
        final date = value as DateTime;
        final label = [
          if (spec is! ui.TimePicker) date.toIso8601String().substring(0, 10),
          if (spec is! ui.DatePicker) TimeOfDay.fromDateTime(date).format(context),
        ].join('  ');
        return action(
          label,
          () => _pick(context, node),
          icon: spec is ui.TimePicker ? Icons.schedule : Icons.calendar_today,
        );
      case ui.ListBox(:final items) || ui.Sidebar(:final items):
        return ListView.builder(
          primary: false,
          itemCount: items.length,
          itemExtent: 38,
          itemBuilder: (context, index) => TextButton(
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              backgroundColor: index == value ? colors.primaryContainer : null,
              foregroundColor: index == value ? accent : colors.onSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            ),
            onPressed: () => node.edit(index),
            child: Text(items[index], maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        );
      case ui.RadioGroup():
        return RadioGroup<int>(
          groupValue: value as int,
          onChanged: (v) => node.edit(v!),
          child: Column(
            children: [
              for (final (index, item) in spec.items.indexed)
                Expanded(
                  child: InkWell(
                    onTap: () => node.edit(index),
                    child: Row(
                      children: [
                        Radio<int>(value: index),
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
        return PopupMenuButton<int>(
          onSelected: node.edit,
          itemBuilder: (_) => [
            for (final (i, item) in spec.items.indexed) PopupMenuItem(value: i, child: Text(item)),
          ],
          child: Center(
            child: Text('${spec.title}  ▾', style: TextStyle(color: accent)),
          ),
        );
      case ui.Picker():
        return DropdownButton<int>(
          isExpanded: true,
          value: value as int,
          items: [
            for (final (i, item) in spec.items.indexed)
              DropdownMenuItem(
                value: i,
                child: Text(item, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => node.edit(v!),
        );
      case ui.TabBar() || ui.SegmentedControl() || ui.PageControl():
        final items = spec is ui.PageControl
            ? List.generate(spec.pages, (i) => '${i + 1}')
            : (spec as ui.Choice).items;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            children: [
              for (final (i, item) in items.indexed)
                Expanded(child: action(item, () => node.edit(i), filled: value == i, plain: true)),
            ],
          ),
        );
    }
  }
}

IconData _icon(String name) => switch (name) {
  'moon.stars.fill' => Icons.dark_mode,
  'heart.fill' || 'heart' => Icons.favorite,
  'leaf.fill' => Icons.eco,
  'mountain.2.fill' => Icons.landscape,
  'sun.max.fill' => Icons.sunny,
  'paperplane.fill' => Icons.send,
  'waveform.path.ecg' => Icons.monitor_heart_outlined,
  'slider.horizontal.3' => Icons.tune,
  'checklist' => Icons.checklist,
  'person.crop.circle' => Icons.account_circle_outlined,
  'text.cursor' => Icons.text_fields,
  'arrow.right' => Icons.arrow_forward,
  'arrow.up.right' => Icons.north_east,
  'doc.on.doc' => Icons.copy,
  'folder.fill' => Icons.folder,
  'books.vertical.fill' => Icons.library_books,
  'tray.fill' => Icons.inbox,
  'bookmark.fill' => Icons.bookmark,
  'chevron.left.forwardslash.chevron.right' => Icons.code,
  'calendar' => Icons.calendar_month,
  'list.bullet' => Icons.list,
  'square.stack.3d.up' => Icons.layers,
  'square.grid.2x2.fill' => Icons.grid_view_rounded,
  _ => Icons.article_outlined,
};

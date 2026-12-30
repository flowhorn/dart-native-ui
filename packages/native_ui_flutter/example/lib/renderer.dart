import 'package:cupertino_ui/cupertino_ui.dart' as ios;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_zero/gallery.dart';

part 'inputs.dart';
part 'cupertino.dart';

enum ControlStyle {
  material('Material'),
  cupertino('Cupertino');

  const ControlStyle(this.label);
  final String label;
}

const accent = Color(0xff2869ea);
const ink = Color(0xff1d2c44);
const muted = Color(0xff64748b);
const tint = Color(0xffeaf1ff);
const outline = Color(0xffd9e1eb);

class _GalleryPlatform extends ui.FlutterPlatform implements GalleryStyling {
  _GalleryPlatform(super.renderer);
  final roles = Expando<GalleryStyle>();

  @override
  void decorateGalleryView(ui.NativeView view, GalleryStyle role) => roles[view] = role;
}

class GalleryRenderer extends ui.FlutterRenderer {
  const GalleryRenderer() : cupertino = false;
  const GalleryRenderer.cupertino() : cupertino = true;
  final bool cupertino;

  @override
  ui.FlutterPlatform createPlatform() => _GalleryPlatform(this);

  GalleryStyle? _role(ui.FlutterNode n) => (n.platform as _GalleryPlatform).roles[n];
  TextStyle _label(ui.FlutterLabel n) {
    final role = _role(n);
    return TextStyle(
      fontSize: n.fontSize,
      height: 1.35,
      color: role == GalleryStyle.secondary ? muted : ink,
      fontWeight: role == GalleryStyle.heading ? FontWeight.w600 : FontWeight.normal,
    );
  }

  @override
  Size measure(ui.FlutterNode node) {
    if (node is ui.FlutterContainer) return Size.zero;
    if (node is ui.FlutterLabel) {
      final painter = TextPainter(
        text: TextSpan(text: node.text, style: _label(node)),
        textDirection: TextDirection.ltr,
      )..layout();
      final size = Size(painter.width.ceilToDouble() + 5, painter.height.ceilToDouble() + 2);
      painter.dispose();
      return size;
    }
    final control = node as ui.FlutterControl<Object?>;
    return switch (control.spec) {
      ui.Toggle() => cupertino ? const Size(51, 31) : const Size(54, 34),
      ui.Checkbox() => const Size.square(28),
      ui.ActivityIndicator() => const Size.square(22),
      ui.ProgressBar() || ui.LevelIndicator() => Size(150, cupertino ? 5 : 8),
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

  @override
  Widget build(BuildContext context, ui.FlutterNode node, Widget? children) {
    switch (node) {
      case ui.FlutterContainer():
        final role = _role(node);
        final panel = role == GalleryStyle.panel;
        if (role == null && node.glassRadius == null) return children!;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: panel
                ? Colors.white
                : role == GalleryStyle.separator
                ? outline
                : tint,
            borderRadius: BorderRadius.circular(node.glassRadius ?? 12),
            border: panel ? Border.all(color: outline) : null,
          ),
          child: children,
        );
      case ui.FlutterLabel():
        return Align(
          alignment: Alignment.centerLeft,
          child: Text(node.text, maxLines: 2, overflow: TextOverflow.ellipsis, style: _label(node)),
        );
      case ui.FlutterControl():
        return _control(context, node);
    }
  }

  Widget _control(BuildContext context, ui.FlutterControl<Object?> node) {
    final value = node.value;
    final spec = node.spec;
    Widget action(
      String name,
      VoidCallback? tap, {
      bool filled = false,
      IconData? icon,
      bool plain = false,
    }) {
      final text = FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 17), const SizedBox(width: 6)],
            Text(name),
          ],
        ),
      );
      if (cupertino) {
        return ios.CupertinoButton(
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          borderRadius: BorderRadius.circular(9),
          color: filled
              ? ios.CupertinoColors.activeBlue
              : plain
              ? null
              : ios.CupertinoColors.systemGrey6,
          foregroundColor: filled ? Colors.white : ios.CupertinoColors.activeBlue,
          onPressed: tap,
          child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 15), child: text),
        );
      }
      return TextButton(
        style: TextButton.styleFrom(
          backgroundColor: filled ? accent : null,
          foregroundColor: filled ? Colors.white : accent,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: plain || filled ? BorderSide.none : const BorderSide(color: outline),
          ),
        ),
        onPressed: tap,
        child: text,
      );
    }

    Widget iconButton(IconData icon, String name, VoidCallback? tap, {Color? color}) => cupertino
        ? Semantics(
            label: name,
            child: ios.CupertinoButton(
              minimumSize: Size.zero,
              padding: EdgeInsets.zero,
              onPressed: tap,
              child: Icon(icon, size: 20, color: color),
            ),
          )
        : IconButton(
            tooltip: name,
            padding: EdgeInsets.zero,
            icon: Icon(icon, size: 20, color: color),
            onPressed: tap,
          );
    switch (spec) {
      case ui.Toggle():
        if (cupertino) return ios.CupertinoSwitch(value: value as bool, onChanged: node.edit);
        return Switch(value: value as bool, onChanged: node.edit);
      case ui.Checkbox():
        if (cupertino) {
          return ios.CupertinoCheckbox(value: value as bool, onChanged: (v) => node.edit(v!));
        }
        return Checkbox(value: value as bool, onChanged: (v) => node.edit(v!));
      case ui.Slider():
        if (cupertino) {
          return ios.CupertinoSlider(
            value: value as double,
            min: spec.min,
            max: spec.max,
            onChanged: node.edit,
          );
        }
        return Slider(value: value as double, min: spec.min, max: spec.max, onChanged: node.edit);
      case ui.DiscreteSlider():
        if (cupertino) {
          return ios.CupertinoSlider(
            value: (value as int).toDouble(),
            max: spec.divisions.toDouble(),
            divisions: spec.divisions,
            onChanged: (v) => node.edit(v.round()),
          );
        }
        return Slider(
          value: (value as int).toDouble(),
          max: spec.divisions.toDouble(),
          divisions: spec.divisions,
          onChanged: (v) => node.edit(v.round()),
        );
      case ui.LevelIndicator() || ui.ProgressBar():
        if (cupertino) {
          return Semantics(
            value: '${((value as double) * 100).round()}%',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: ColoredBox(
                color: ios.CupertinoColors.systemGrey5,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: ColoredBox(
                    color: spec is ui.LevelIndicator && value > 0.8
                        ? ios.CupertinoColors.systemOrange
                        : ios.CupertinoColors.activeBlue,
                  ),
                ),
              ),
            ),
          );
        }
        return LinearProgressIndicator(
          value: value as double,
          borderRadius: BorderRadius.circular(6),
          color: spec is ui.LevelIndicator && value > 0.8 ? Colors.orange : accent,
          backgroundColor: tint,
        );
      case ui.ActivityIndicator():
        if (cupertino) {
          return value == true ? const ios.CupertinoActivityIndicator() : const SizedBox.shrink();
        }
        return value == true
            ? const CircularProgressIndicator(strokeWidth: 2)
            : const SizedBox.shrink();
      case ui.Stepper():
        final v = value as double;
        void step(double delta) => node.edit((v + delta).clamp(spec.min, spec.max).toDouble());
        return Row(
          children: [
            Expanded(
              child: iconButton(
                Icons.remove,
                'Decrement',
                v > spec.min ? () => step(-spec.step) : null,
              ),
            ),
            Expanded(
              child: iconButton(
                Icons.add,
                'Increment',
                v < spec.max ? () => step(spec.step) : null,
              ),
            ),
          ],
        );
      case ui.Rating():
        return Row(
          children: [
            for (var i = 1; i <= 5; i++)
              Expanded(
                child: iconButton(
                  i <= (value as int) ? Icons.star : Icons.star_border,
                  '$i stars',
                  () => node.edit(i == value ? 0 : i),
                  color: i <= value ? Colors.amber.shade700 : muted,
                ),
              ),
          ],
        );
      case ui.Field() || ui.TextArea():
        return _Editor(node, cupertino);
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
        if (cupertino) {
          return ios.CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            color: Color(0xff000000 | (value as int)),
            onPressed: () => _cupertinoColor(context, node),
            child: Semantics(label: 'Choose color'),
          );
        }
        return FilledButton(
          onPressed: () => _chooseColor(context, node),
          style: FilledButton.styleFrom(backgroundColor: Color(0xff000000 | (value as int))),
          child: Semantics(label: 'Choose color'),
        );
      case ui.Calendar():
        if (cupertino) return _InlineDate(node);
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
                  node.edit(_combine(value, day, TimeOfDay.fromDateTime(value))),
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
          () => cupertino ? _cupertinoDate(context, node) : _pick(context, node),
          icon: spec is ui.TimePicker ? Icons.schedule : Icons.calendar_today,
        );
      case ui.ListBox(:final items) || ui.Sidebar(:final items):
        if (cupertino) return _cupertinoList(node, items);
        return ListView.builder(
          primary: false,
          itemCount: items.length,
          itemExtent: 38,
          itemBuilder: (context, index) => TextButton(
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              backgroundColor: index == value ? tint : null,
              foregroundColor: index == value ? accent : ink,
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
                        if (cupertino)
                          ios.CupertinoRadio<int>(value: index)
                        else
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
        if (cupertino) {
          return action('${spec.title}  ▾', () => _actionSheet(context, spec.items, node.edit));
        }
        return PopupMenuButton<int>(
          onSelected: node.edit,
          itemBuilder: (_) => [
            for (final (i, item) in spec.items.indexed) PopupMenuItem(value: i, child: Text(item)),
          ],
          child: Center(
            child: Text('${spec.title}  ▾', style: const TextStyle(color: accent)),
          ),
        );
      case ui.Picker():
        if (cupertino) {
          return action(
            '${spec.items[value as int]}  ▾',
            () => _cupertinoPicker(context, node, spec),
          );
        }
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
        if (cupertino && items.length > 1) {
          return ios.CupertinoSlidingSegmentedControl<int>(
            groupValue: value as int,
            onValueChanged: (v) {
              if (v != null) node.edit(v);
            },
            children: {
              for (final (i, item) in items.indexed)
                i: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(item, style: const TextStyle(fontSize: 13, color: ink)),
                ),
            },
          );
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xffedf1f7),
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

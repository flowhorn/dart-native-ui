part of '../native_ui_flutter_cupertino.dart';

typedef _Node = ui.FlutterControl<Object?>;

/// A local draft lets Cancel and barrier dismissal leave the control untouched.
Future<void> _pickerSheet<T extends Object>(
  BuildContext context,
  _Node node,
  T initial,
  Widget Function(T value, ValueChanged<T> update) picker,
) async {
  var draft = initial;
  final picked = await showCupertinoModalPopup<T>(
    context: context,
    builder: (context) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ColoredBox(
          color: CupertinoColors.systemBackground.resolveFrom(context),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    CupertinoButton(
                      onPressed: () => Navigator.pop(context, draft),
                      child: const Text('Done'),
                    ),
                  ],
                ),
                SizedBox(
                  height: 216,
                  child: StatefulBuilder(
                    builder: (context, update) =>
                        picker(draft, (value) => update(() => draft = value)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  if (picked != null && !node.isDisposed) node.edit(picked);
}

Future<void> _pick(BuildContext context, _Node node) {
  final old = node.value as DateTime;
  final mode = switch (node.spec) {
    ui.TimePicker() => CupertinoDatePickerMode.time,
    ui.DatePicker() => CupertinoDatePickerMode.date,
    _ => CupertinoDatePickerMode.dateAndTime,
  };
  return _pickerSheet<DateTime>(
    context,
    node,
    old,
    (_, update) => CupertinoDatePicker(
      mode: mode,
      initialDateTime: old,
      use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      onDateTimeChanged: (picked) => update(
        combineDateTime(
          old,
          node.spec is ui.TimePicker ? old : picked,
          (node.spec is ui.DatePicker ? old : picked).hour,
          (node.spec is ui.DatePicker ? old : picked).minute,
        ),
      ),
    ),
  );
}

Future<void> _cupertinoColor(BuildContext context, _Node node) => _pickerSheet<int>(
  context,
  node,
  node.value as int,
  (rgb, update) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      Container(width: 240, height: 36, color: Color(0xff000000 | rgb)),
      for (final shift in [16, 8, 0])
        SizedBox(
          width: 280,
          child: CupertinoSlider(
            max: 255,
            divisions: 255,
            value: ((rgb >> shift) & 255).toDouble(),
            activeColor: Color(0xff000000 | (255 << shift)),
            onChanged: (v) => update((rgb & ~(255 << shift)) | (v.round() << shift)),
          ),
        ),
    ],
  ),
);

Future<void> _cupertinoPicker(BuildContext context, _Node node, ui.Picker spec) async {
  final index = node.value as int;
  final controller = FixedExtentScrollController(initialItem: index);
  try {
    await _pickerSheet<int>(
      context,
      node,
      index,
      (_, update) => CupertinoPicker(
        itemExtent: 36,
        scrollController: controller,
        onSelectedItemChanged: update,
        children: [for (final option in spec.items) Center(child: Text(option))],
      ),
    );
  } finally {
    controller.dispose();
  }
}

Future<void> _actionSheet(
  BuildContext context,
  List<String> items,
  ValueChanged<int> choose,
) async {
  final choice = await showCupertinoModalPopup<int>(
    context: context,
    builder: (context) => CupertinoActionSheet(
      actions: [
        for (final (index, item) in items.indexed)
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, index),
            child: Text(item),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
    ),
  );
  if (choice != null && context.mounted) choose(choice);
}

Widget _cupertinoList(_Node node, List<String> items) => ListView.separated(
  primary: false,
  itemCount: items.length,
  separatorBuilder: (_, _) =>
      const SizedBox(height: 1, child: ColoredBox(color: CupertinoColors.separator)),
  itemBuilder: (context, index) => CupertinoListTile(
    title: Text(items[index], style: const TextStyle(fontSize: 15)),
    trailing: node.value == index
        ? const Icon(CupertinoIcons.checkmark, size: 18, color: CupertinoColors.activeBlue)
        : null,
    onTap: () => node.edit(index),
  ),
);

/// Keep the wheel mounted while scrolling, resetting it on external writes.
class _InlineDate extends StatefulWidget {
  const _InlineDate(this.node);
  final _Node node;
  @override
  State<_InlineDate> createState() => _InlineDateState();
}

class _InlineDateState extends State<_InlineDate> {
  late DateTime initial = widget.node.value as DateTime;
  late DateTime selected = initial;
  @override
  void didUpdateWidget(_InlineDate previous) {
    super.didUpdateWidget(previous);
    final next = widget.node.value as DateTime;
    if (next != selected) initial = selected = next;
  }

  @override
  Widget build(BuildContext context) => CupertinoDatePicker(
    key: ValueKey(initial),
    mode: CupertinoDatePickerMode.date,
    initialDateTime: initial,
    onDateTimeChanged: (day) {
      selected = combineDateTime(selected, day, selected.hour, selected.minute);
      widget.node.edit(selected);
    },
  );
}

part of 'renderer.dart';

typedef _Node = ui.FlutterControl<Object?>;

/// A local draft lets Cancel and barrier dismissal leave the control untouched.
Future<void> _pickerSheet<T extends Object>(
  BuildContext context,
  _Node node,
  T initial,
  Widget Function(T value, ValueChanged<T> update) picker,
) async {
  var draft = initial;
  final picked = await ios.showCupertinoModalPopup<T>(
    context: context,
    builder: (context) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ColoredBox(
          color: ios.CupertinoColors.systemBackground.resolveFrom(context),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ios.CupertinoButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ios.CupertinoButton(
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

Future<void> _cupertinoDate(BuildContext context, _Node node) {
  final old = node.value as DateTime;
  final mode = switch (node.spec) {
    ui.TimePicker() => ios.CupertinoDatePickerMode.time,
    ui.DatePicker() => ios.CupertinoDatePickerMode.date,
    _ => ios.CupertinoDatePickerMode.dateAndTime,
  };
  return _pickerSheet<DateTime>(
    context,
    node,
    old,
    (_, update) => ios.CupertinoDatePicker(
      mode: mode,
      initialDateTime: old,
      use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      onDateTimeChanged: (picked) => update(
        _combine(
          old,
          node.spec is ui.TimePicker ? old : picked,
          TimeOfDay.fromDateTime(node.spec is ui.DatePicker ? old : picked),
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
          child: ios.CupertinoSlider(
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
      (_, update) => ios.CupertinoPicker(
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
  final choice = await ios.showCupertinoModalPopup<int>(
    context: context,
    builder: (context) => ios.CupertinoActionSheet(
      actions: [
        for (final (index, item) in items.indexed)
          ios.CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, index),
            child: Text(item),
          ),
      ],
      cancelButton: ios.CupertinoActionSheetAction(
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
  separatorBuilder: (_, _) => const Divider(height: 1, color: outline),
  itemBuilder: (context, index) => ios.CupertinoListTile(
    title: Text(items[index], style: const TextStyle(fontSize: 15, color: ink)),
    trailing: node.value == index
        ? const Icon(Icons.check, size: 18, color: ios.CupertinoColors.activeBlue)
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
  Widget build(BuildContext context) => ios.CupertinoDatePicker(
    key: ValueKey(initial),
    mode: ios.CupertinoDatePickerMode.date,
    initialDateTime: initial,
    onDateTimeChanged: (day) {
      selected = _combine(selected, day, TimeOfDay.fromDateTime(selected));
      widget.node.edit(selected);
    },
  );
}

part of '../native_ui_flutter_material.dart';

Future<void> _pick(BuildContext context, ui.FlutterControl<Object?> node) async {
  final old = node.value as DateTime;
  var day = old;
  var time = TimeOfDay.fromDateTime(old);
  if (node.spec is! ui.TimePicker) {
    final picked = await showDatePicker(
      context: context,
      initialDate: old,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (picked == null || !context.mounted) return;
    day = picked;
  }
  if (node.spec is! ui.DatePicker) {
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked == null) return;
    time = picked;
  }
  if (!node.isDisposed) node.edit(combineDateTime(old, day, time.hour, time.minute));
}

Future<void> _chooseColor(BuildContext context, ui.FlutterControl<Object?> node) async {
  var rgb = node.value as int;
  final picked = await showDialog<int>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => AlertDialog(
        title: const Text('Choose color'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(height: 36, width: 240, color: Color(0xff000000 | rgb)),
            for (final shift in [16, 8, 0])
              Slider(
                max: 255,
                divisions: 255,
                value: ((rgb >> shift) & 255).toDouble(),
                activeColor: Color(0xff000000 | (255 << shift)),
                onChanged: (v) =>
                    update(() => rgb = (rgb & ~(255 << shift)) | (v.round() << shift)),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, rgb), child: const Text('Apply')),
        ],
      ),
    ),
  );
  if (picked != null && !node.isDisposed) node.edit(picked);
}

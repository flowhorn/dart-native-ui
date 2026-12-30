part of 'renderer.dart';

class _Editor extends StatefulWidget {
  const _Editor(this.node);
  final ui.FlutterControl<Object?> node;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final controller = TextEditingController(text: widget.node.value as String);
  @override
  void didUpdateWidget(_Editor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = widget.node.value as String;
    if (controller.text != text) controller.text = text;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.node.spec;
    final multi = spec is ui.TextArea;
    final hint = spec is ui.Field ? spec.purpose : null;
    return TextField(
      controller: controller,
      obscureText: spec is ui.SecureField,
      onChanged: widget.node.edit,
      maxLines: multi ? null : 1,
      expands: multi,
      style: const TextStyle(fontSize: 14),
      autofillHints: hint == null
          ? null
          : [
              switch (hint) {
                'phone' => AutofillHints.telephoneNumber,
                'code' => AutofillHints.oneTimeCode,
                'postal' => AutofillHints.postalCode,
                'url' => AutofillHints.url,
                _ => hint,
              },
            ],
      keyboardType: switch (spec) {
        ui.EmailField() => TextInputType.emailAddress,
        ui.PhoneField() => TextInputType.phone,
        ui.UrlField() => TextInputType.url,
        ui.IntegerField() || ui.OneTimeCodeField() => TextInputType.number,
        ui.DecimalField() => const TextInputType.numberWithOptions(decimal: true, signed: true),
        ui.TextArea() => TextInputType.multiline,
        _ => TextInputType.text,
      },
      inputFormatters: [
        if (spec is ui.IntegerField || spec is ui.DecimalField)
          TextInputFormatter.withFunction((old, next) {
            final format = spec is ui.IntegerField
                ? RegExp(r'^-?[0-9]*$')
                : RegExp(r'^-?[0-9]*[.,]?[0-9]*$');
            return format.hasMatch(next.text) ? next : old;
          }),
      ],
      decoration: InputDecoration(
        isDense: true,
        hintText: spec is ui.Field ? spec.placeholder : 'Notes',
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: outline),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        suffixIcon: spec is ui.ComboBox
            ? PopupMenuButton<String>(
                icon: const Icon(Icons.expand_more),
                onSelected: widget.node.edit,
                itemBuilder: (_) => [
                  for (final item in spec.items) PopupMenuItem(value: item, child: Text(item)),
                ],
              )
            : null,
      ),
    );
  }
}

DateTime _combine(DateTime old, DateTime day, TimeOfDay time) {
  final make = old.isUtc ? DateTime.utc : DateTime.new;
  return make(
    day.year,
    day.month,
    day.day,
    time.hour,
    time.minute,
    old.second,
    old.millisecond,
    old.microsecond,
  );
}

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
  if (!node.isDisposed) node.edit(_combine(old, day, time));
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

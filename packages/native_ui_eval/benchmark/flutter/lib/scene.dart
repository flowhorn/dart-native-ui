import 'package:flutter/widgets.dart';
import 'package:native_ui_eval/labels.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;

Widget _label(String text) => Text(text, style: const TextStyle(fontSize: Labels.fontSize));

class _Renderer extends ui.FlutterRenderer {
  const _Renderer();

  @override
  Widget build(BuildContext context, ui.FlutterNode node, Widget? children) =>
      node is ui.FlutterLabel ? _label(node.text) : children!;
}

/// Identical widgets and state changes for the widget test and macOS AOT runner.
class LabelScene {
  LabelScene(this.labels, {required this.retained, this.components = false});
  final bool components;
  late ComponentLabels columnModel;
  final Labels labels;
  final bool retained;
  final width = ValueNotifier(Labels.width);
  late final title = ValueNotifier(labels.title(labels.count - 1));
  late ui.NativeElement last;
  void build(ui.NativeElement root) {
    if (components) {
      columnModel = ComponentLabels(labels);
      last = columnModel.build(root);
    } else {
      last = labels.build(root);
    }
  }

  Widget column() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < labels.count; i++)
        SizedBox(
          height: Labels.rowHeight,
          child: i == labels.count - 1
              ? ValueListenableBuilder<String>(
                  valueListenable: title,
                  builder: (_, text, _) => _label(text),
                )
              : _label(labels.title(i)),
        ),
    ],
  );

  Widget mount() => Directionality(
    textDirection: TextDirection.ltr,
    child: Align(
      alignment: Alignment.topLeft,
      child: ValueListenableBuilder<double>(
        valueListenable: width,
        builder: (_, w, child) => SizedBox(width: w, height: labels.height, child: child),
        child: retained ? ui.NativeUiHost(renderer: const _Renderer(), build: build) : column(),
      ),
    ),
  );

  void change(Operation op, int i) {
    switch (op) {
      case Operation.mount:
        throw StateError('Mount a new widget tree instead');
      case Operation.resize:
        width.value = labels.widthAt(i);
      case Operation.update:
        if (components) {
          columnModel.update(i);
        } else if (retained) {
          last.text = labels.updateAt(i);
        } else {
          title.value = labels.updateAt(i);
        }
    }
  }

  String expectedText(Operation op, int i) =>
      op == Operation.update ? labels.updateAt(i) : labels.title(labels.count - 1);
  Rect expectedRect(Operation op, int i) => Rect.fromLTWH(
    0,
    labels.height - Labels.rowHeight,
    op == Operation.resize ? labels.widthAt(i) : Labels.width,
    Labels.rowHeight,
  );

  void dispose() {
    width.dispose();
    title.dispose();
  }
}

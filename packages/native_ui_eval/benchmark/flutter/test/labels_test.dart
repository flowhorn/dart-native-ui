import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_ui_eval/labels.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;

Widget _label(String text) => Text(text, style: const TextStyle(fontSize: Labels.fontSize));

class _Renderer extends ui.FlutterRenderer {
  const _Renderer();

  @override
  Widget build(BuildContext context, ui.FlutterNode node, Widget? children) =>
      node is ui.FlutterLabel ? _label(node.text) : children!;
}

Benchmark fixture(WidgetTester tester, Labels labels, Operation op, {required bool retained}) {
  final width = ValueNotifier(Labels.width);
  final title = ValueNotifier(labels.title(labels.count - 1));
  late ui.NativeElement last;
  void build(ui.NativeElement root) => last = labels.build(root);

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

  Future<void> mount() => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: ValueListenableBuilder<double>(
          valueListenable: width,
          builder: (_, w, child) => SizedBox(width: w, height: labels.height, child: child),
          child: retained ? ui.NativeUiHost(renderer: const _Renderer(), build: build) : column(),
        ),
      ),
    ),
    phase: EnginePhase.layout,
  );

  Future<void> unmount() => tester.pumpWidget(const SizedBox.shrink(), phase: EnginePhase.layout);

  return Benchmark(
    prepare: op == Operation.mount ? null : mount,
    sample: (i) => timeAsync(() {
      switch (op) {
        case Operation.mount:
          return mount();
        case Operation.resize:
          width.value = labels.widthAt(i);
        case Operation.update:
          if (retained) {
            last.text = labels.updateAt(i);
          } else {
            title.value = labels.updateAt(i);
          }
      }
      return tester.pump(Duration.zero, EnginePhase.layout);
    }),
    verify: (i) async {
      final expected = op == Operation.update ? labels.updateAt(i) : labels.title(labels.count - 1);
      expect(find.byType(Text), findsNWidgets(labels.count));
      expect(
        tester.getRect(find.text(expected)),
        Rect.fromLTWH(0, labels.height - Labels.rowHeight, width.value, Labels.rowHeight),
      );
      if (op == Operation.mount) await unmount();
    },
    dispose: () async {
      await unmount();
      width.dispose();
      title.dispose();
    },
  );
}

void main() {
  testWidgets('compare direct Flutter widgets and the Native UI host', (tester) async {
    final labels = Labels(const int.fromEnvironment('EVAL_ROWS', defaultValue: 24));
    final suite = EvalSuite(
      platform: 'flutter',
      mode: 'flutter_test debug through layout',
      samples: const int.fromEnvironment('EVAL_SAMPLES', defaultValue: 30),
      warmup: const int.fromEnvironment('EVAL_WARMUP', defaultValue: 5),
    );
    await tester.binding.setSurfaceSize(Size(Labels.wide, labels.height));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await labels.run(
      suite,
      baseline: (op) => fixture(tester, labels, op, retained: false),
      nativeUi: (op) => fixture(tester, labels, op, retained: true),
    );
    suite.save(
      const String.fromEnvironment('EVAL_OUTPUT', defaultValue: 'build/eval/flutter.json'),
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_ui_eval/labels.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_eval_flutter/gallery.dart';
import 'package:native_ui_eval_flutter/scene.dart';

Benchmark fixture(
  WidgetTester tester,
  Labels labels,
  Operation op, {
  required bool retained,
  bool components = false,
}) {
  final scene = LabelScene(labels, retained: retained, components: components);
  Future<void> mount() => tester.pumpWidget(scene.mount(), phase: EnginePhase.layout);
  Future<void> unmount() => tester.pumpWidget(const SizedBox.shrink(), phase: EnginePhase.layout);

  return Benchmark(
    prepare: op == Operation.mount ? null : mount,
    sample: (i) => timeAsync(() {
      if (op == Operation.mount) return mount();
      scene.change(op, i);
      return tester.pump(Duration.zero, EnginePhase.layout);
    }),
    verify: (i) async {
      final expected = scene.expectedText(op, i);
      expect(find.byType(Text), findsNWidgets(labels.count));
      expect(tester.getRect(find.text(expected)), scene.expectedRect(op, i));
      if (op == Operation.mount) await unmount();
    },
    dispose: () async {
      await unmount();
      scene.dispose();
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
      components: (op) => fixture(tester, labels, op, retained: true, components: true),
    );
    await tester.binding.setSurfaceSize(gallerySize);
    await runGallery(
      suite,
      (root) => root == null
          ? tester.pump(Duration.zero, EnginePhase.layout)
          : tester.pumpWidget(root, phase: EnginePhase.layout),
    );
    suite.save(
      const String.fromEnvironment('EVAL_OUTPUT', defaultValue: 'build/eval/flutter.json'),
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}

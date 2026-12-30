import 'dart:ffi';
import 'dart:io';

import 'package:native_ui_eval/labels.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

final _library = DynamicLibrary.open(Platform.environment['EVAL_APPKIT']!);
final _measure = _library
    .lookupFunction<
      Double Function(Int32, Int32, Double, Double, Double, Bool),
      double Function(int, int, double, double, double, bool)
    >('measureColumn');
final _clear = _library.lookupFunction<Void Function(), void Function()>('clearColumn');

Benchmark direct(Labels labels, Operation op) {
  double run(Operation action, int i) {
    final us = _measure(
      action.index,
      labels.count,
      action == Operation.resize ? labels.widthAt(i) : Labels.width,
      Labels.rowHeight,
      Labels.fontSize,
      action == Operation.update && i.isEven,
    );
    if (us < 0) throw StateError('AppKit fixture failed to apply $action');
    return us;
  }

  return Benchmark(
    prepare: () {
      if (op != Operation.mount) run(Operation.mount, 0);
    },
    sample: (i) => run(op, i),
    verify: (_) {
      if (op == Operation.mount) _clear();
    },
    dispose: _clear,
  );
}

Benchmark retained(Labels labels, Operation op) {
  NativeElement? tree;
  late NativeElement last;
  void mount() {
    final root = tree = NativeElement.root();
    last = labels.build(root);
    root.layout(width: Labels.width, height: labels.height);
  }

  void clear() {
    tree?.dispose();
    tree = null;
  }

  return Benchmark(
    prepare: op == Operation.mount ? null : mount,
    sample: (i) => timeSync(() {
      switch (op) {
        case Operation.mount:
          mount();
        case Operation.resize:
          tree!.layout(width: labels.widthAt(i), height: labels.height);
        case Operation.update:
          last.text = labels.updateAt(i);
      }
    }),
    verify: (i) {
      final width = op == Operation.resize ? labels.widthAt(i) : Labels.width;
      if (tree!.children.length != labels.count ||
          last.frame !=
              (
                left: 0.0,
                top: labels.height - Labels.rowHeight,
                width: width,
                height: Labels.rowHeight,
              )) {
        throw StateError('Unexpected Yoga geometry ${last.frame}');
      }
      if (op == Operation.mount) clear();
    },
    dispose: clear,
  );
}

int setting(String name, int fallback) => int.parse(Platform.environment[name] ?? '$fallback');

Future<void> main() => runNativeUi(
  title: 'Native UI · AppKit benchmarks',
  build: (_) {},
  onReady: (window) async {
    final suite = EvalSuite(
      platform: 'appkit',
      mode: 'Objective-C -O3 / Zero AOT',
      warmup: setting('EVAL_WARMUP', 5),
      samples: setting('EVAL_SAMPLES', 30),
    );
    final labels = Labels(setting('EVAL_ROWS', 24));
    await labels.run(
      suite,
      baseline: (op) => direct(labels, op),
      nativeUi: (op) => retained(labels, op),
    );
    suite.save(Platform.environment['EVAL_OUTPUT']!);
    window.close();
  },
);

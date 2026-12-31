import 'dart:ffi';
import 'dart:io';

import 'package:native_ui_core/apple.dart' show AppleView;
import 'package:native_ui_eval/labels.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

final _library = DynamicLibrary.open(Platform.environment['EVAL_APPKIT']!);
final _measure = _library
    .lookupFunction<
      Double Function(Int32, Int32, Double, Double, Double, Bool),
      double Function(int, int, double, double, double, bool)
    >('measureColumn');
final _textMatches = _library
    .lookupFunction<
      Bool Function(Pointer<Void>, Int32, Bool),
      bool Function(Pointer<Void>, int, bool)
    >('columnTextMatches');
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
      if (op == Operation.update &&
          !_textMatches((last.view as AppleView).handle, labels.count, i.isEven)) {
        throw StateError('AppKit label did not receive the expected text');
      }
      if (op == Operation.mount) clear();
    },
    dispose: clear,
  );
}

// Time the stages independently on a fresh fixture. Fixed-height, stretched rows
// keep all frames unchanged, so the setter can safely be timed on its own.
Future<void> diagnose(EvalSuite suite, Labels labels) async {
  final tree = NativeElement.root();
  try {
    final last = labels.build(tree);
    tree.layout(width: Labels.width, height: labels.height);
    final root = tree.style.yoga;
    final leaf = last.style.yoga;
    final prefix = 'labels/${labels.count}/update';
    await suite.measure(
      '$prefix/view-text',
      Benchmark(sample: (i) => timeSync(() => last.view.text = labels.updateAt(i))),
    );
    await suite.measure(
      '$prefix/yoga',
      Benchmark(
        sample: (i) {
          last.view.text = labels.updateAt(i);
          return timeSync(() {
            leaf.markDirty();
            root.calculateLayout(width: Labels.width, height: labels.height);
          });
        },
        verify: (_) {
          if (root.isDirty || last.frame.width != Labels.width) {
            throw StateError('Yoga failed to lay out the changed label');
          }
        },
      ),
    );
    // Consume pending layout from the forced Yoga pass before timing a clean root.
    tree.relayout();
    await suite.measure(
      '$prefix/clean-relayout',
      Benchmark(sample: (_) => timeSync(tree.relayout)),
    );
  } finally {
    tree.dispose();
  }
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
    await diagnose(suite, labels);
    suite.save(Platform.environment['EVAL_OUTPUT']!);
    window.close();
  },
);

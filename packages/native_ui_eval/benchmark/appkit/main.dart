import 'dart:ffi';
import 'dart:io';

import 'package:native_ui_core/apple.dart' show AppleView;
import 'package:native_ui_eval/labels.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

import 'gallery.dart';
import 'swiftui.dart';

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
final _framesMatch = _library
    .lookupFunction<
      Bool Function(Pointer<Void>, Int32, Double, Double),
      bool Function(Pointer<Void>, int, double, double)
    >('columnFramesMatch');
final _clear = _library.lookupFunction<Void Function(), void Function()>('clearColumn');

// Move one point at a time between the same endpoints as the resize pair.
class _DragLabels extends Labels {
  _DragLabels(super.count);
  @override
  double widthAt(int iteration) {
    const span = Labels.wide - Labels.width;
    return Labels.wide - ((iteration + 1) % (2 * span) - span).abs();
  }
}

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

Benchmark retained(Labels labels, Operation op, {bool components = false}) {
  late ComponentLabels column;
  NativeElement? tree;
  late NativeElement last;
  void mount() {
    final root = tree = NativeElement.root();
    if (components) {
      column = ComponentLabels(labels);
      last = column.build(root);
    } else {
      last = labels.build(root);
    }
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
          if (components) {
            column.update(i);
          } else {
            last.text = labels.updateAt(i);
          }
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
      if (op == Operation.resize &&
          !_framesMatch((tree!.view as AppleView).handle, labels.count, width, Labels.rowHeight)) {
        throw StateError('Unexpected AppKit frames at width $width');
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

// Time full Yoga calculation and direct writes separately from the retained
// resize. Only text changes keep all frames unchanged on this fixture.
Future<void> diagnose(EvalSuite suite, Labels labels) async {
  final tree = NativeElement.root();
  try {
    final last = labels.build(tree);
    tree.layout(width: Labels.width, height: labels.height);
    final root = tree.style.yoga;
    final leaf = last.style.yoga;
    final resize = 'labels/${labels.count}/resize';
    await suite.measure(
      '$resize/yoga',
      Benchmark(
        sample: (i) =>
            timeSync(() => root.calculateLayout(width: labels.widthAt(i), height: labels.height)),
        verify: (i) {
          if (last.frame.width != labels.widthAt(i)) throw StateError('Unexpected Yoga width');
        },
      ),
    );
    tree.relayout();
    final rows = tree.children;
    void writeFrames(double w) {
      tree.view.frame = (left: 0.0, top: 0.0, width: w, height: labels.height);
      for (var j = 0; j < rows.length; j++) {
        rows[j].view.frame = (
          left: 0.0,
          top: j * Labels.rowHeight,
          width: w,
          height: Labels.rowHeight,
        );
      }
    }

    await suite.measure(
      '$resize/views',
      Benchmark(
        sample: (i) => timeSync(() => writeFrames(labels.widthAt(i))),
        verify: (i) {
          if (!_framesMatch(
            (tree.view as AppleView).handle,
            labels.count,
            labels.widthAt(i),
            Labels.rowHeight,
          )) {
            throw StateError('Unexpected native frames');
          }
        },
      ),
    );
    writeFrames(Labels.width);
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
    final path = Platform.environment['EVAL_SWIFTUI'];
    final swift = path == null ? null : SwiftUI(DynamicLibrary.open(path));
    final suite = EvalSuite(
      platform: 'appkit',
      mode: 'Objective-C -O3 / Zero AOT${swift == null ? "" : " / SwiftUI -O"}',
      warmup: setting('EVAL_WARMUP', 5),
      samples: setting('EVAL_SAMPLES', 30),
    );
    final labels = Labels(setting('EVAL_ROWS', 24));
    await labels.run(
      suite,
      baseline: (op) => direct(labels, op),
      nativeUi: (op) => retained(labels, op),
      components: (op) => retained(labels, op, components: true),
      swiftUI: swift == null ? null : (op) => swift.labels(labels, op),
    );
    final drag = _DragLabels(labels.count);
    await suite.compare(
      'labels/${labels.count}/drag',
      baseline: direct(drag, Operation.resize),
      nativeUi: retained(drag, Operation.resize),
      components: retained(drag, Operation.resize, components: true),
      swiftUI: swift?.labels(drag, Operation.resize),
    );
    await diagnose(suite, labels);
    await runGallery(suite, _library, swift);
    suite.save(Platform.environment['EVAL_OUTPUT']!);
    window.close();
  },
);

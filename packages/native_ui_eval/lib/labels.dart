/// Shared fixture for evaluating the overhead of the retained control tree.
library;

import 'package:native_ui_core/tree.dart';

import 'native_ui_eval.dart';

enum Operation { mount, resize, update }

class Labels {
  Labels(this.count) {
    if (count < 1) throw ArgumentError.value(count);
  }
  final int count;
  static const rowHeight = 24.0;
  static const width = 320.0;
  static const wide = 480.0;
  static const fontSize = 14.0;
  double get height => count * rowHeight;
  String title(int index) => 'Row $index';
  double widthAt(int iteration) => iteration.isEven ? wide : width;
  String updateAt(int iteration) => iteration.isEven ? 'Changed' : title(count - 1);

  NativeElement build(NativeElement root) {
    for (var i = 0; i < count; i++) {
      root.label(title(i), fontSize: fontSize).style.height = rowHeight;
    }
    return root.children.last;
  }

  Future<void> run(
    EvalSuite suite, {
    required Benchmark Function(Operation) baseline,
    required Benchmark Function(Operation) nativeUi,
  }) async {
    for (final op in Operation.values) {
      await suite.compare(
        'labels/$count/${op.name}',
        baseline: baseline(op),
        nativeUi: nativeUi(op),
      );
    }
  }
}

import 'dart:ffi';

import 'package:native_ui_core/apple.dart' show AppleView;
import 'package:native_ui_eval/gallery.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> runGallery(EvalSuite suite, DynamicLibrary library) {
  final measure = library
      .lookupFunction<Double Function(Int32, Double, Bool), double Function(int, double, bool)>(
        'measurePage',
      );
  final verify = library
      .lookupFunction<
        Bool Function(Pointer<Void>, Double, Bool, Bool),
        bool Function(Pointer<Void>, double, bool, bool)
      >('verifyPage');
  final clear = library.lookupFunction<Void Function(), void Function()>('clearPage');

  Benchmark fixture(GalleryOp op, {required bool retained}) {
    NativeElement? tree;
    late RetainedPage page;

    void dispose() {
      if (retained) {
        tree?.dispose();
        tree = null;
      } else {
        clear();
      }
    }

    double run(GalleryOp action, int i) {
      final w = ControlsPage.widthAt(action, i);
      final high = ControlsPage.highAt(action, i);
      if (!retained) return measure(action.index, w, high);
      return timeSync(() {
        if (action == GalleryOp.mount) {
          tree = NativeElement.root();
          page = RetainedPage()..build(tree!);
        }
        switch (action) {
          case GalleryOp.mount || GalleryOp.resize || GalleryOp.stack:
            tree!.layout(width: w, height: ControlsPage.height(w));
          case GalleryOp.controls || GalleryOp.update:
            page.update(high, status: action == GalleryOp.update);
        }
      });
    }

    return Benchmark(
      prepare: op == GalleryOp.mount
          ? null
          : () {
              run(GalleryOp.mount, 0);
            },
      sample: (i) => run(op, i),
      verify: (i) {
        final handle = retained ? (tree!.view as AppleView).handle : nullptr;
        final high = ControlsPage.highAt(op, i);
        final w = ControlsPage.widthAt(op, i);
        if (!verify(handle, w, high, op == GalleryOp.update && high)) {
          throw StateError(
            'AppKit gallery verification failed for $op at $w (retained=$retained, sample $i)',
          );
        }
        if (op == GalleryOp.mount) dispose();
      },
      dispose: dispose,
    );
  }

  return ControlsPage.run(
    suite,
    baseline: (op) => fixture(op, retained: false),
    nativeUi: (op) => fixture(op, retained: true),
  );
}

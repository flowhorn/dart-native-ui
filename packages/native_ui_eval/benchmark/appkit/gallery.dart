import 'dart:ffi';

import 'package:native_ui_core/apple.dart' show AppleView;
import 'package:native_ui_eval/gallery.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> runGallery(EvalSuite suite, DynamicLibrary library) async {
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

  Benchmark fixture(
    GalleryOp op, {
    required bool retained,
    bool fullLayout = false,
    bool components = false,
  }) {
    NativeElement? tree;
    late GalleryPage page;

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
          page = (components ? ComponentPage() : RetainedPage())..build(tree!);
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
              // Exposing the raw Yoga node opts out of local geometry reuse.
              if (fullLayout && tree!.style.yoga.isDirty) {
                throw StateError('Expected a clean Yoga tree after mount');
              }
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

  await ControlsPage.run(
    suite,
    baseline: (op) => fixture(op, retained: false),
    nativeUi: (op) => fixture(op, retained: true),
    components: (op) => fixture(op, retained: true, components: true),
  );

  await suite.measure(
    'gallery/update/full-layout',
    fixture(GalleryOp.update, retained: true, fullLayout: true),
  );

  final prepareFeedback = library.lookupFunction<Void Function(), void Function()>(
    'prepareFeedback',
  );
  final clearFeedback = library.lookupFunction<Void Function(), void Function()>('clearFeedback');
  final measureFeedback = library
      .lookupFunction<
        Double Function(Pointer<Void>, Pointer<Void>, Double),
        double Function(Pointer<Void>, Pointer<Void>, double)
      >('measureFeedback');

  Benchmark feedback({required bool retained, bool components = false}) {
    NativeElement? tree;
    Pointer<Void> slider = nullptr, progress = nullptr;
    var callbacks = 0;
    return Benchmark(
      prepare: () {
        if (!retained) return prepareFeedback();
        final root = tree = NativeElement.root();
        if (components) {
          buildComponentFeedback(root, () => callbacks++);
        } else {
          final meter = root.control(ProgressBar(value: 0.25));
          root.control(
            Slider(
              value: 0.25,
              onChanged: (value) {
                callbacks++;
                meter.value = value;
              },
            ),
          );
        }
        slider = (root.children.last.view as AppleView).handle;
        progress = (root.children.first.view as AppleView).handle;
      },
      sample: (i) {
        final us = measureFeedback(slider, progress, i.isEven ? 0.75 : 0.25);
        if (us < 0 || (retained && callbacks != i + 1)) {
          throw StateError('Expected a single synchronous progress update at sample $i');
        }
        return us;
      },
      dispose: () {
        if (retained) {
          tree?.dispose();
        } else {
          clearFeedback();
        }
      },
    );
  }

  await suite.compare(
    'gallery/feedback',
    baseline: feedback(retained: false),
    nativeUi: feedback(retained: true),
    components: feedback(retained: true, components: true),
  );
}

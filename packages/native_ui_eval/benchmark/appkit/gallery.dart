import 'dart:ffi';

import 'package:native_ui_core/apple.dart' show AppleView;
import 'package:native_ui_eval/gallery.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

import 'swiftui.dart';

Future<void> runGallery(EvalSuite suite, DynamicLibrary library, SwiftUI? swift) async {
  final measure = library
      .lookupFunction<Double Function(Int32, Double, Double), double Function(int, double, double)>(
        'measurePage',
      );
  final verify = library
      .lookupFunction<
        Bool Function(Pointer<Void>, Double, Double, Bool),
        bool Function(Pointer<Void>, double, double, bool)
      >('verifyPage');
  final clear = library.lookupFunction<Void Function(), void Function()>('clearPage');

  final attach = library
      .lookupFunction<Void Function(Pointer<Void>, Double), void Function(Pointer<Void>, double)>(
        'attachScroller',
      );
  final detach = library.lookupFunction<Void Function(), void Function()>('detachScroller');
  final scroll = library.lookupFunction<Double Function(Double), double Function(double)>(
    'scrollPage',
  );

  Benchmark fixture(
    GalleryOp op, {
    required bool retained,
    bool fullLayout = false,
    bool components = false,
  }) {
    NativeElement? tree;
    late GalleryPage page;

    Pointer<Void> handle() => retained ? (tree!.view as AppleView).handle : nullptr;
    void dispose() {
      if (op == GalleryOp.scroll) detach();
      if (retained) {
        tree?.dispose();
        tree = null;
      } else {
        clear();
      }
    }

    double run(GalleryOp action, int i) {
      if (action == GalleryOp.scroll) {
        final us = scroll(ControlsPage.offsetAt(i));
        if (us < 0) throw StateError('Scroll offset mismatch at $i');
        return us;
      }
      final w = op == GalleryOp.scroll ? ControlsPage.narrow : ControlsPage.widthAt(action, i);
      final level = ControlsPage.levelAt(action, i);
      if (!retained) return measure(action.index, w, level);
      return timeSync(() {
        if (action == GalleryOp.mount) {
          tree = NativeElement.root();
          page = (components ? ComponentPage() : RetainedPage())..build(tree!);
        }
        switch (action) {
          case GalleryOp.mount || GalleryOp.resize || GalleryOp.stack:
            tree!.layout(width: w, height: ControlsPage.height(w));
          case GalleryOp.controls || GalleryOp.update:
            page.update(level, status: action == GalleryOp.update);
          case GalleryOp.animate:
            tree!.layout(width: w, height: ControlsPage.height(w));
            page.update(level, status: false);
          case GalleryOp.scroll:
            throw StateError('Scroll runs in the viewport');
        }
      });
    }

    return Benchmark(
      prepare: op == GalleryOp.mount
          ? null
          : () {
              run(GalleryOp.mount, 0);
              if (op == GalleryOp.scroll) attach(handle(), ControlsPage.viewportHeight);
              // Exposing the raw Yoga node opts out of local geometry reuse.
              if (fullLayout && tree!.style.yoga.isDirty) {
                throw StateError('Expected a clean Yoga tree after mount');
              }
            },
      sample: (i) => run(op, i),
      verify: (i) {
        final level = ControlsPage.levelAt(op, i);
        final w = ControlsPage.widthAt(op, i);
        if (!verify(handle(), w, level, op == GalleryOp.update && level == .75)) {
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
    swiftUI: swift?.gallery,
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

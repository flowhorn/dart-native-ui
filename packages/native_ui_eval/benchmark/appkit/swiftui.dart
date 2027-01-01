import 'dart:ffi';

import 'package:native_ui_eval/gallery.dart';
import 'package:native_ui_eval/labels.dart';
import 'package:native_ui_eval/native_ui_eval.dart';

/// NSHostingView runs on the same AppKit thread as the other Apple variants.
/// The Swift timer excludes FFI, input generation, checks and teardown.
class SwiftUI {
  SwiftUI(DynamicLibrary library)
    : _measure = library
          .lookupFunction<
            Double Function(Int32, Double, Double, Double, Bool, Double, Double),
            double Function(int, double, double, double, bool, double, double)
          >('measureSwiftUI'),
      _clear = library.lookupFunction<Void Function(), void Function()>('clearSwiftUI');

  final double Function(int, double, double, double, bool, double, double) _measure;
  final void Function() _clear;

  Benchmark labels(Labels labels, Operation op) => _fixture(
    mount: op == Operation.mount,
    run: (i) => _measure(
      labels.count,
      i >= 0 && op == Operation.resize ? labels.widthAt(i) : Labels.width,
      labels.height,
      .25,
      i >= 0 && op == Operation.update && i.isEven,
      0,
      0,
    ),
  );

  Benchmark gallery(GalleryOp op) => _fixture(
    mount: op == GalleryOp.mount,
    run: (i) {
      final scroll = op == GalleryOp.scroll;
      final width = i < 0 && !scroll ? ControlsPage.initial : ControlsPage.widthAt(op, i);
      final level = ControlsPage.levelAt(op, i);
      return _measure(
        0,
        width,
        ControlsPage.height(width),
        level,
        op == GalleryOp.update && level == .75,
        scroll ? ControlsPage.viewportHeight : 0,
        scroll ? ControlsPage.offsetAt(i) : 0,
      );
    },
  );

  Benchmark _fixture({required bool mount, required double Function(int) run}) {
    double checked(int i) {
      final us = run(i);
      if (us < 0) throw StateError('SwiftUI verification failed ($us) at iteration $i');
      return us;
    }

    return Benchmark(
      prepare: mount
          ? null
          : () {
              checked(-1);
            },
      sample: checked,
      verify: mount ? (_) => _clear() : null,
      dispose: _clear,
    );
  }
}

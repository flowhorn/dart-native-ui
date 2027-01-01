/// Common main-thread display link and synthetic key input for the macOS runners.
library;

import 'dart:ffi';
import 'dart:io';

enum Phase { animate, scroll, input }

typedef _Step = Void Function(Int32, Int32);

final driver = DynamicLibrary.open(Platform.environment['EVAL_DRIVER']!);

void runDisplay(void Function(Phase, int) update, {Pointer<Void>? container}) {
  final start = driver
      .lookupFunction<
        Bool Function(Pointer<Void>, Pointer<Void>, Pointer<NativeFunction<_Step>>),
        bool Function(Pointer<Void>, Pointer<Void>, Pointer<NativeFunction<_Step>>)
      >('startDisplay');
  // One callback for the process lifetime. The driver exits after the final phase.
  final callback = NativeCallable<_Step>.isolateLocal((int phase, int index) {
    try {
      update(Phase.values[phase], index);
    } catch (error, stack) {
      stderr.writeln('$error\n$stack');
      exit(1);
    }
  });
  if (!start(NativeApi.initializeApiDLData, container ?? nullptr, callback.nativeFunction)) {
    throw StateError('Expected a main-thread Dart isolate');
  }
}

// Match the Swift and Objective-C paths. The index represents 120 Hz time slots,
// independent of the requested rate and any missed callbacks.
double _triangle(int i, int span) => (span - (i % (span * 2) - span).abs()).toDouble();
double animatedWidth(int i) => 1032 + 4 * _triangle(i, 64);
double animatedLevel(int i) => .25 + _triangle(i, 64) / 128;
double scrollOffset(int i) => 4 * _triangle(i, 118);

# native_ui_eval

Compare a Native UI implementation with a direct implementation on the same host.
The library depends only on the shared tree. The Flutter runner resolves its
own dependencies, so it can also run on machines without Xcode or Yoga.

## Run

From the repository root, with the corresponding SDK installed, run

```sh
tool/eval.sh flutter
tool/eval.sh appkit
EVAL_ROWS=100 EVAL_WARMUP=10 EVAL_SAMPLES=100 tool/eval.sh all
```

The Flutter runner uses the Flutter SDK. The AppKit runner requires the
[Zero host prerequisites](../native_ui_zero), Xcode and an Apple Silicon Mac.
The combined command skips AppKit on other machines. Defaults are 24 rows,
5 warmups and 30 measured iterations per implementation and operation.

Each run prints median and p95 in microseconds and writes the samples,
runtime information and summaries to `build/eval/flutter.json` or
`build/eval/appkit.json`. Save these files separately to compare revisions.
A median ratio of 1.2 means Native UI took 20% longer than the direct
implementation. A zero baseline yields a null ratio. p95 uses nearest rank.

## What the results mean

Both sides build a column of 24-point rows with 14-point labels. Each pair
runs the direct version first, then Native UI, with independent warmups.

| Workload | Timed work |
| --- | --- |
| mount | Create a fresh tree and lay it out at 320 points wide |
| resize | Alternate the existing tree between 480 and 320 points |
| update | Change the final label between its original text and Changed |

Setup, verification and disposal run outside the timers. Mount includes
construction. Every iteration checks the final row's geometry. The suite
includes no platform startup, window creation, painting or GPU measurements.

- **Flutter** uses a direct `Column` with a `ValueListenableBuilder` on the last
  label and the same `Text` widget as the Native UI renderer. Both run through
  the layout phase of a debug widget test. This captures widget test overhead
  and debug checks. Use this runner to track regressions within Flutter.
- **AppKit** uses detached `NSTextField` labels on the same macOS main thread.
  The Objective-C baseline sets frames directly and updates text in place.
  Its timer runs inside the compiled library. The Zero AOT version goes
  through the Dart tree, Yoga and native view bindings. The baseline uses
  known row geometry, so the ratio includes the cost of general layout.

Compare within each pair. The two hosts use different build modes and
measurement boundaries. Repeat on an idle machine before drawing conclusions.

## Extend

Use [Labels](lib/labels.dart) to run these workloads on a new platform. Pass
two factories that return independent [Benchmark](lib/native_ui_eval.dart)
instances. For a different workload use `EvalSuite.compare` directly.

```dart
final suite = EvalSuite(platform: 'my-host', mode: 'release');
await suite.compare(
  'counter/update',
  baseline: Benchmark(sample: (i) => timeSync(() => direct.update(i))),
  nativeUi: Benchmark(sample: (i) => timeSync(() => retained.update(i))),
);
suite.save('build/eval/my-host.json');
```

Use `timeAsync` when you need to wait for a layout pass. A native timer can
return its own elapsed microseconds. Provide `prepare`, `verify` and `dispose`
callbacks to manage fixtures and detect a no-op implementation. A failed
verification aborts the pair and still runs cleanup.

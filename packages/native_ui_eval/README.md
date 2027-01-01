# native_ui_eval

Compare a Native UI implementation with a direct implementation on the same host.
The gallery workloads also compare the retained tree with widgets and signals.
The Flutter benchmark resolves its own dependencies. Both Flutter modes are
independent of Yoga.

## Run

From the repository root, with the corresponding SDK installed, run

```sh
tool/eval.sh flutter
tool/eval.sh flutter --release
tool/eval.sh appkit
EVAL_ROWS=100 EVAL_WARMUP=10 EVAL_SAMPLES=100 tool/eval.sh all
```

The debug runner uses the Flutter SDK. For release builds on macOS, install
Xcode and use `flutter --release` or `all --release` with the script. It
generates a macOS application in `build/eval/flutter_runner`, builds it with
`flutter build macos --release`, and runs the binary. The app checks
`kReleaseMode` and exits after exporting its results. The script uses Python 3
to validate and format the output. The AppKit runner requires the
[Zero host prerequisites](../native_ui_zero), Xcode and an Apple Silicon Mac.
The combined command skips AppKit on other machines. Defaults are 24 rows,
5 warmups and 30 measured iterations per implementation and operation.

Each run prints median and p95 in microseconds and writes the samples,
runtime information and summaries to `build/eval/flutter.json`, `build/eval/flutter-release.json` or
`build/eval/appkit.json`. Save these files separately to compare revisions.
A median ratio of 1.2 means Native UI took 20% longer than the direct
implementation. A zero baseline yields a null ratio. p95 uses nearest rank.

## What the results mean

Each workload runs the direct version first, then retained Native UI and,
when available, the component tree. Each version has independent warmups.
The runners measure CPU work through layout. Window creation,
startup, painting, GPU work and OS input delivery are outside these tests.

### Responsive controls page

The JSON includes an extra `components` measurement for each gallery workload.
Divide its median by the `native_ui` median to get `components_to_native_ui`.
For example, 1.05 means the component version took 5% longer. Check the
absolute difference too, especially for sub-microsecond operations.

The [shared page](lib/gallery.dart) models the gallery’s Controls screen.
It has a heading, two panels, 12 nested rows and an intrinsically sized
status label. Each row reserves 25% of its inner width for the caption.
The two panels share space equally and stack below 840 points. Together
they contain two switches, two checkboxes, four sliders and four progress
bars. The component version builds the same views using rows and columns.
The last slider and meter share a signal, and the footer reads a separate
signal so that the controls-only workload leaves text alone. The fixture
excludes navigation, hidden pages and gallery decoration.
`EVAL_ROWS` only changes the separate label column.

| Workload | Timed work |
| --- | --- |
| `gallery/mount` | Create and lay out the 1032 × 500 page |
| `gallery/resize` | Alternate between 1032 and 1232 points wide with panels side by side |
| `gallery/stack` | Alternate between 1032 × 500 and 620 × 872, changing the flex axis |
| `gallery/controls` | Programmatically change the last slider and meter between 25% and 75% |
| `gallery/update` | Change those controls and the status text, including intrinsic text layout |
| `gallery/feedback` (AppKit) | Dispatch a slider action, read its value and write it to a progress bar |

- [Direct AppKit](benchmark/appkit/gallery.m) uses Objective-C frame arithmetic
  and native controls. Both Native UI variants use Yoga. All three verify
  the nested native frames, control states and status after every sample.
- AppKit records `gallery/update/full-layout` under `diagnostics`. It exposes
  the raw Yoga node before sampling to disable local text layout. Compare it
  with the Native UI side of `gallery/update`. Both runs measure the new
  status label, update the controls and verify the same native frames.
- `gallery/feedback` isolates a pair of controls without a window or layout.
  It sets the slider before timing `sendAction:to:` and checks the meter
  immediately on return. Direct AppKit uses an Objective-C target. Native UI
  uses a normal Dart `onChanged` callback and verifies it ran exactly once.
  The component variant uses `SignalControl<double>` to update the signal
  shared with a `SignalProgressBar` synchronously. This measures dispatch and value transfer,
  excluding drawing.
- [Direct Flutter](benchmark/flutter/lib/gallery.dart) uses Material widgets,
  `Flex`, `Expanded`, `LayoutBuilder` and value listeners. The retained page
  uses the gallery’s `MaterialRenderer` and shared `root.layoutBuilder` API.
  All three check the rendered bounds and values of all controls, the
  label count, and the status text and position. The Material environment
  stays mounted outside the timer.
- Flutter also records `gallery/resize/without-callback` under `diagnostics`.
  It configures the same two-column layout once. Percentage widths still
  resolve on every resize. Compare it with the Native UI side of
  `gallery/resize` to isolate the cost of the responsive builder.
  This diagnostic stays above the breakpoint throughout.

### Label column

Both sides build a column of 24-point rows with 14-point labels.

| Workload | Timed work |
| --- | --- |
| mount | Create a fresh tree and lay it out at 320 points wide |
| resize | Alternate the existing tree between 480 and 320 points |
| update | Change the final label between its original text and Changed |
| drag (AppKit) | Step the width one point at a time between 320 and 480, reversing at each endpoint |

Setup, verification and disposal run outside the timers. Mount includes
construction. Every iteration checks the final row's geometry. The suite
includes no platform startup, window creation, painting or GPU measurements.

- **Flutter** uses a direct `Column` with a `ValueListenableBuilder` on the last
  label and the same `Text` widget as the Native UI renderer. Both modes use
  [the same widgets](benchmark/flutter/lib/scene.dart). Debug uses a widget
  test through the layout phase. Release uses Flutter's AOT engine and a
  separate offscreen render tree. It runs build, layout and tree finalization
  synchronously, excluding vsync, and verifies the rendered paragraph count,
  final text and geometry after each sample. Debug includes test harness and
  assertion costs, so compare direct and retained timings within each mode.
- **AppKit** uses detached `NSTextField` labels on the same macOS main thread.
  The Objective-C baseline sets frames directly and updates text in place.
  Its timer runs inside the compiled library. The Zero AOT version goes
  through the Dart tree, Yoga and native view bindings. Both implementations
  check the root and every native label frame after each resize and drag step.

Compare within each pair. The two hosts use different build modes and
measurement boundaries. Repeat on an idle machine before drawing conclusions.

## Diagnose an AppKit resize

The direct implementation uses known row geometry. Native UI uses Yoga on
mount and reuses the positions and heights of these stretched rows on width
changes. The drag pair checks that this works across many successive widths.
See [width reuse conditions](../native_ui_yoga/README.md#width-changes) for
when a full layout is required.

The report times two additional operations on a separate fixture.
`resize/yoga` forces the full Yoga calculation at alternating widths.
`resize/views` sets the same native frames through Dart with known geometry.
Each diagnostic has its own timer and verification.

## Diagnose an AppKit update

The fixed-height, stretched rows keep their dimensions when text changes.
Both implementations set the final field’s string and verify it after timing.
Yoga has never needed to measure these labels, so Native UI can skip layout
while the root is clean. Content-sized labels still invalidate their cached
measurements and reflow. The report also includes three independent diagnostics.

| Metric | Timed work |
| --- | --- |
| `view-text` | Dart view setter, UTF-8 conversion, FFI and the AppKit write |
| `yoga` | Force a dirty leaf and calculate layout after an untimed text change |
| `clean-relayout` | Check an unchanged viewport and clean Yoga root, then return |

These are separate experiments. Their medians need not sum to the full update.
Vary `EVAL_ROWS` to see how each cost scales. Calling the view setter alone
bypasses automatic layout and is only a diagnostic here.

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

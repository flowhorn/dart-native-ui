# native_ui_eval

Compare direct AppKit, SwiftUI and Flutter with the Native UI retained API
and the component tree with signals.
The Flutter benchmark resolves its own dependencies. Both Flutter modes are
independent of Yoga.

## Run

From the repository root, with the corresponding SDK installed, run

```sh
tool/eval.sh flutter
tool/eval.sh flutter --release
tool/eval.sh appkit
EVAL_ROWS=24 EVAL_WARMUP=40 EVAL_SAMPLES=300 tool/eval.sh all --release
```

The debug runner uses the Flutter SDK. For release builds on macOS, install
Xcode and use `flutter --release` or `all --release` with the script. It
generates a macOS application in `build/eval/flutter_runner`, builds it with
`flutter build macos --release`, and runs the binary. The app checks
`kReleaseMode` and exits after exporting its results. The script uses Python 3
to validate and format the output. The AppKit runner requires the
[Zero host prerequisites](../native_ui_zero), Xcode and an Apple Silicon Mac.
On macOS 15 or newer, `appkit` and `all` also build the SwiftUI fixtures
with Swift 6 and optimization enabled. The combined command skips the Apple
runner on other machines. Defaults are 24 rows,
5 warmups and 30 measured iterations per implementation and operation.

Each run prints median and p95 in microseconds and writes the samples,
runtime information and summaries to `build/eval/flutter.json`, `build/eval/flutter-release.json` or
`build/eval/appkit.json`. Save these files separately to compare revisions.
A median ratio of 1.2 means Native UI took 20% longer than the direct
implementation. A zero baseline yields a null ratio. p95 uses nearest rank.

## On-screen gallery

Run `tool/eval.sh display` on an Apple Silicon Mac with macOS 15+, Xcode,
the Flutter and Zero prerequisites above, and Screen Recording access for
the invoking terminal. Keep the 1288 × 500 point content area fully visible
on one display, leave the pointer outside the gallery and avoid other loads.
The observer filters capture to the benchmark PID and window ID. It stores
timestamps and region hashes only. The command opens and closes seven
release apps in sequence and writes `build/eval/display.md`, `display.json`,
per-app results, raw logs and frame hashes. It takes about four minutes on
a 120 Hz display. For a longer comparison of selected apps, run

```sh
EVAL_SECONDS=15 EVAL_TARGETS=appkit,swiftui,zero tool/eval.sh display
# Build and run the native baselines without a Flutter or Dart SDK
EVAL_TARGETS=appkit,swiftui tool/eval.sh display
# Compare input with the default and immediate AppKit progress bars
EVAL_INPUT_ONLY=1 EVAL_SECONDS=10 EVAL_TARGETS=appkit,appkit-instant,zero tool/eval.sh display
```

The standalone **swiftui** app uses Swift, SwiftUI, NSHostingView and the
shared Objective-C display driver. It contains no Dart runtime, Flutter
engine or Yoga. **appkit** uses Objective-C AppKit directly. **zero**
and **zero-retained** use Zero AOT with Yoga and AppKit. **flutter**,
**components** and **retained** use Flutter release on macOS, with direct
Material, component and retained implementations respectively. Each process
runs the same responsive two-panel gallery fixture. This covers the controls
page, excluding navigation and hidden pages.

The driver requests 60 Hz and then 120 Hz if supported by the window's screen.
It leaves the macOS refresh mode unchanged. The system can vary refresh and
the application can combine changes. Each phase has one second of warmup
and four seconds of measurement by default. The shared display link supplies
elapsed time to all targets. Each framework schedules its normal layout,
drawing and presentation. Unlike the synchronous suite, SwiftUI is free to
batch changes.

| Phase | Visible change observed |
| --- | --- |
| Animation | Panel heading moves while width varies from 1032 to 1288 points and back and the slider and meter vary from 25% to 75% |
| Scroll | Labels move through a 620 × 400 viewport at 480 points per second, reversing at each end of the stacked document |
| Input | A synthetic space key toggles the slider, meter and footer about every 210 ms on an otherwise stationary page |

A separate ScreenCaptureKit observer reads WindowServer display timestamps
and compares sampled pixels in the relevant region. FPS counts changed
images per elapsed second. The p95 gap measures spacing between changes.
The estimated missed count is the positive difference between elapsed
target slots and observed changes. It includes updates combined by the
framework, adaptive refresh and possible capture loss. The raw capture
count includes repeated content. A smaller capture count than the target
limits conclusions about the app's own drops. The observer adds system
load even though its CPU and memory are excluded from app totals.

The optional **appkit-instant** control run uses the direct AppKit page
with the same immediate progress indicator as Zero. It contains no Dart.
The normal AppKit baseline keeps the system fill animation. The observer
tracks the status text independently of intermediate meter frames.

Input latency starts when the driver posts a local NSEvent and ends at the
WindowServer timestamp of the changed footer. All targets use the same
AppKit event monitor to trigger the update. A response must have a single
visible transition between dispatch and the next key. The report counts
unmatched events. This tests the event queue and visual response, excluding
hardware, framework-specific key routing and physical pixel response.
The request rate does not force the panel to refresh at a fixed frequency
during the mostly idle input phase.

The input log records the post, dispatch and handler-return timestamps.
The report separates queue time, synchronous handler work (including the
Dart call and any immediate writes), and the interval from return to the
observed change. This last interval includes deferred rendering and display
scheduling. Only matched events contribute to the stage medians. Medians
are computed independently, so their sum can differ from the median total.
Use `gallery/feedback` for direct slider target/action timing. Use the
on-screen test to measure presentation. The `gallery/update` microbenchmark
alternates two status strings, so it exercises warmed label measurements
and does not predict the cost of measuring a new string on every edit.

CPU is the change in process user and system CPU time divided by wall time,
with one busy core at 100%. Memory is the median and maximum sampled
`ri_phys_footprint` at roughly 10 Hz. Both include the application runtime
and shared driver, excluding other processes such as WindowServer.
Results depend on display mode, system load and thermal state.

Run the observer analysis tests with
`python3 -m unittest discover packages/native_ui_eval/benchmark/display`.

## Synchronous results

Each workload runs the direct version first, followed by retained Native UI,
components and SwiftUI when available. Each version has independent warmups.
The timers measure elapsed time for synchronous work through layout. Window
creation, startup, GPU presentation, vsync and OS input delivery are excluded.
Avoid interpreting these results as FPS, dropped frames or touch latency.

### SwiftUI

In this suite Dart selects each input and calls a Swift library via FFI.
The [SwiftUI fixtures](benchmark/swiftui/Fixtures.swift) run on the same macOS
main thread as AppKit. They use `NSHostingView`, SwiftUI controls, Observation,
a responsive stack and a SwiftUI scroll view. The runner passes identical
sizes, values and scroll offsets to the different frameworks. Swift measures
inside the library to exclude the FFI call. `appkit.json` includes the
`swiftui` samples and `components_to_swiftui` median ratio. A ratio of 0.8
means the components took 80% of SwiftUI's time for that workload.

Mount includes creating a fresh hosting view. Each subsequent step updates
the existing view and calls `layoutSubtreeIfNeeded()`. This forces SwiftUI to
process each change separately. A live app may combine changes into one
frame. AppKit can sometimes complete the same task with just a property
setter. This comparison measures those different update paths together with
their respective frameworks. It cannot isolate Yoga's contribution.

The SwiftUI views record the displayed inputs when their bodies evaluate
and observe the last label or final meter frame. The recording hooks run
inside the timer. The runner checks these results and the visible scroll
rectangle after the timer stops. The isolated AppKit target/action test
and Yoga diagnostics have no SwiftUI counterpart.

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
| `gallery/animate` | Advance one frame of a synchronized panel resize and slider/meter animation |
| `gallery/scroll` | Scroll the stacked page by 8 points and process the viewport change |
| `gallery/feedback` (AppKit) | Dispatch a slider action, read its value and write it to a progress bar |

Animation uses a deterministic 64-step cycle. Width varies between 1032
and 1288 points while the last slider and meter move from 25% to 75% and
back. Each sample includes applying the interpolated values and layout.
The framework animation clocks are excluded.

The scroll fixture mounts the entire 620 × 872 stacked page in a 620 × 400
viewport before sampling. The offset travels between 0 and 472 points in
both directions. AppKit and its two Native UI variants share an
`NSScrollView` and clip-view timer. SwiftUI uses `ScrollPosition.scrollTo`
on its own `ScrollView`. Both Apple scroll fixtures use offscreen windows.
Flutter uses `ScrollController.jumpTo` on a `SingleChildScrollView`. Each
runner checks the resulting position every step. This measures scrolling
existing content without virtualization or gesture recognition.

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
  shared with a `SignalProgressBar` synchronously. This measures dispatch
  and value transfer, excluding drawing.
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

All variants build a column of 24-point rows with 14-point labels.

| Workload | Timed work |
| --- | --- |
| mount | Create a fresh tree and lay it out at 320 points wide |
| resize | Alternate the existing tree between 480 and 320 points |
| update | Change the final label between its original text and Changed |
| drag (Apple runner) | Step the width one point at a time between 320 and 480, reversing at each endpoint |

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

Compare within each host. The runners use different build modes and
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

# native_ui_zero

A Flutter Zero debug and release host for Apple Silicon macOS 14+. The root isolate
runs on the AppKit thread and the host manages one native window. See the
[workspace guide](../../README.md) for requirements and Git installation.

From the repository root run `dart run packages/native_ui_zero/example/main.dart`.
The [example](example/main.dart) uses a native label and three AppKit buttons.
The [smoke test](example/smoke.dart) exercises button delivery and resize.

The [runtime manifest](tool/runtime.py) pins the framework, SDK tools,
compiler and engine notices to one revision of
[Flutter Zero](https://github.com/knopp/flutter_zero/tree/2750f4fc9e845f498151c1cb9b2aaab876158361).
Update all checksums and SDK byte ranges together when changing engine revisions.

Run `dart run packages/native_ui_zero/example/showcase.dart --debug` for the
[interactive control gallery](example/showcase.dart). Drag the slider to
update the progress bar and percentage through a Dart `onChanged` callback,
or change the names to compare both SDKs. The [control smoke test](example/controls_smoke.dart)
checks value updates and measurement. Run `tool/test_tracking.sh` from the
repository root to verify callbacks during AppKit tracking.

The gallery uses the optional `sidebar:` parameter for an AppKit split view.
The Navigation page demonstrates push, Back and tab state. The live event
readout uses `glass()`. Run `dart run packages/native_ui_zero/test/navigation.dart`
to check page restoration and disposal.

## Hot reload

For a standalone application run `dart run -Dnative_ui.debug=true bin/main.dart`
or set `debug: true` in `runNativeUi`. The gallery also accepts `--debug`.
The default launcher builds a release binary without a VM service.

The debug launcher watches Dart sources used by the incremental compiler.
On save it sends the compiled changes to the local Dart VM service, then
calls `ext.flutter.reassemble`. The host builds a replacement Yoga tree
offscreen, swaps the content in the existing AppKit window and disposes
the old views. Compilation errors leave the last build running. If the
builder throws, its partial tree is discarded. Already loaded Dart code
and changes to your own model are not rolled back.

- Pass a **named function or instance method** as `build`. A previously
  captured inline closure can keep its old implementation. See the
  [counter](example/main.dart) and [gallery](../native_ui_gallery/lib/src/gallery.dart).
- Give controls a stable key unique in the window, for example
  `root.control(const TextField(), key: 'profile.name')`. On reload the
  same control type keeps edits in memory without firing callbacks.
  Untouched controls pick up new defaults. An out-of-range value falls
  back to the new initial value. Keyed text fields can also restore focus
  and selection. Undo history and native view identity are transient.
- Keep application state outside the builder. Recreate view references on
  each build. Use `window.root` to get the current tree. The gallery restores
  its page and stack depth explicitly. Unkeyed controls start fresh.
- Relaunch after changing native code, package dependencies, window or
  sidebar construction, `main`, `onReady`, or unsupported VM structure changes.
  The debug host runs on Apple Silicon macOS.

Run `python3 tool/test_hot_reload.py` from the workspace root to exercise a
real debug session, rejected edits, a failed build and state recovery.

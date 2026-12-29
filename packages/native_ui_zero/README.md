# native_ui_zero

A Flutter Zero release host for Apple Silicon macOS 14+. The root isolate
runs on the AppKit thread and the host manages one native window. See the
[workspace guide](../../README.md) for requirements and Git installation.

From the repository root run `dart run packages/native_ui_zero/example/main.dart`.
The [example](example/main.dart) uses a native label and three AppKit buttons.
The [smoke test](example/smoke.dart) exercises button delivery and resize.

The [runtime manifest](tool/runtime.py) pins the framework, SDK tools,
compiler and engine notices to one revision of
[Flutter Zero](https://github.com/knopp/flutter_zero/tree/2750f4fc9e845f498151c1cb9b2aaab876158361).
Update all checksums and SDK byte ranges together when changing engine revisions.

Run `dart run packages/native_ui_zero/example/showcase.dart` for the
[interactive control gallery](example/showcase.dart). Drag the slider to
update the progress bar and percentage through a Dart `onChanged` callback,
or change the names to compare both SDKs. The [control smoke test](example/controls_smoke.dart)
checks value updates and measurement. Run `tool/test_tracking.sh` from the
repository root to verify callbacks during AppKit tracking.

The gallery uses the optional `sidebar:` parameter for an AppKit split view.
The Navigation page demonstrates push, Back and tab state. The live event
readout uses `glass()`. Run `dart run packages/native_ui_zero/test/navigation.dart`
to check page restoration and disposal.

This release launcher requires a fresh run after changes. Upstream Flutter
Zero hot reload requires a debug runtime.

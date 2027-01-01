# AppKit and browser gallery

This example hosts [the shared gallery](../../packages/native_ui_gallery)
using Zero on macOS and the DOM on the web. It owns the sidebar, platform
decoration, HTML, CSS and browser tests. Flutter has its own
[gallery app](../../packages/native_ui_flutter/example).

From the repository root, resolve the workspace once with `dart pub get`.
Then run one of these commands.

| Goal | Command |
| --- | --- |
| macOS with hot reload | `dart run examples/gallery/bin/main.dart --debug` |
| macOS release | `dart run examples/gallery/bin/main.dart` |
| Browser with hot reload | `tool/run_web.sh --debug` |
| Static site in `build/gallery` | `tool/build_web.sh` |
| Browser tests | `(cd examples/gallery && dart test -p chrome test/web_gallery_test.dart)` |

## Migrating from the Zero gallery

The old `packages/native_ui_zero/example/showcase.dart` entry point moved to
[bin/main.dart](bin/main.dart). Browser scripts keep their names.

If you imported `package:native_ui_zero/gallery.dart`, add `native_ui_gallery`
as a direct dependency at the same revision and import
`package:native_ui_gallery/native_ui_gallery.dart`. The shared `Gallery`
provides the page builder. See [the adapter](lib/src/gallery/gallery.dart)
for the optional `decorateView` and `markStatus` hooks that give this example
its platform styling. Ordinary `runNativeUi` callers need no import changes.

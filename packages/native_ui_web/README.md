# native_ui_web

Browser backend for the shared native UI controls. Use the standalone package
for plain DOM elements, or import `package:native_ui/web.dart` for the
[Yoga host](../native_ui/lib/web.dart). The standalone backend depends on
`native_ui_core` and `web`. It can run without Flutter, Zero or a layout engine.

## Use a standalone control

```dart
import 'package:native_ui_web/native_ui_web.dart';
import 'package:web/web.dart' as dom;

void main() {
  final kit = WebPlatform();
  final bar = kit.control(ProgressBar(value: 0.6));
  final slider = kit.control(Slider(value: 0.6, onChanged: (v) => bar.value = v));
  dom.document.body!
    ..appendChild(slider.element)
    ..appendChild(bar.element);
}
```

A `WebView` owns its DOM element and registered listeners. Call `dispose()`
when removing a standalone view. In a retained tree, the host handles cleanup.
Programmatic value writes are silent. Controls dispatch user edits through
ordinary synchronous Dart callbacks. A detached custom element can be wrapped
with `kit.wrap(element)` and mounted as a leaf.

## Browser behavior

- Date and time fields, color, range, checkbox, select, progress and meter
  use browser elements. Browser and locale determine native picker appearance.
- Other controls use DOM compositions. Calendar is a Monday-first month
  grid with English captions. The sidebar, tabs and segments use buttons.
  Text content hints map to HTML autocomplete tokens where available.
- `WebPlatform` installs default CSS once. Set `--nui-accent` on a parent
  to change the accent, or pass `installStyles: false` for custom styles.
  Glass uses CSS backdrop blur. The built-in SVG set covers gallery symbols.
  Supply `symbolBuilder` for other icon sets.
- The [gallery entry point](../native_ui_zero/web/main.dart) mounts
  the same Dart gallery used on macOS. Run `tool/run_web.sh --debug`
  from the workspace root for [stateful hot reload](../../README.md#web-hot-reload).
  Omit `--debug` for the static build.

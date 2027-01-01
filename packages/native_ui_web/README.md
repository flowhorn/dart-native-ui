# native_ui_web

Browser backend for the shared native UI controls. Use the standalone package
for plain DOM elements, or import `package:native_ui/web.dart` for the
[Yoga host](../native_ui/lib/web.dart). The standalone backend depends on
`native_ui_core` and `web`. It can run without Flutter, Zero or a layout engine.

[Create a standalone browser app](../../templates#browser-with-dom-controls) with a Yoga host, live reload and a Chrome test.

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

## Themes

```dart
final platform = WebPlatform(theme: WebTheme.browser);
// Use the same platform when mounting WebHost or creating standalone views.
platform.theme = WebTheme.styled;
```

- `WebTheme.styled` is the default. Override `--nui-accent` for a different accent.
- `WebTheme.browser` uses browser-drawn form controls, including a switch
  where supported and a checkbox fallback. Composites such as the calendar,
  segmented control and tabs keep layout and selection cues.
- `WebTheme.custom` keeps structural CSS and adds `.nui-custom` to each
  view. Target a control with a selector like `button.nui-custom.nui-action`.

Changing the theme updates existing DOM elements in place. The Yoga host
automatically remeasures them. Separate platforms can use different themes
on the same page. The gallery keeps its own sidebar and page styling.

## Browser behavior

- Date and time fields, color, range, checkbox, select, progress and meter
  use browser elements. Browser and locale determine native picker appearance.
- Other controls use DOM compositions. Calendar is a Monday-first month
  grid with English captions. The sidebar, tabs and segments use buttons.
  Text content hints map to HTML autocomplete tokens where available.
- `WebPlatform` installs default CSS once. Set `--nui-accent` on a parent
  to change the accent. Pass `installStyles: false` to skip stylesheet injection.
  Glass uses CSS backdrop blur. The built-in SVG set covers gallery symbols.
  Supply `symbolBuilder` for other icon sets.
- The [gallery entry point](../../examples/gallery/web/main.dart) mounts
  the same Dart gallery used on macOS. Run `tool/run_web.sh --debug`
  from the workspace root for [stateful hot reload](../../README.md#web-hot-reload).
  Omit `--debug` for the static build.

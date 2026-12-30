# native_ui

Create a native control tree with [Yoga](https://github.com/hippolabs-org/dart-yoga)
in a host that runs Dart on the platform main thread.

```dart
import 'package:native_ui/native_ui.dart';

Future<NativeElement> createRow() async {
  await Yoga.initialize();
  final root = NativeElement.root();
  root.style
    ..flexDirection = .row
    ..alignItems = .center
    ..gap = 12;
  final message = root.label('Ready');
  root.button('Start', onPressed: () => message.text = 'Running');
  root.layout(width: 320, height: 60);
  return root;
}
```

Mount the root view in your host and call `layout` on resize. Text updates
reflow the tree automatically. Call `relayout()` after changing styles or
adding or disposing children. Call `root.dispose()` at teardown. See the
[workspace guide](../../README.md) for host setup and examples.

Use `root.control(Slider(value: 0.4))` to create a typed control.
The returned element exposes its native `value`. For platform-specific
classes use the optional SDK packages and `root.mount(kit.view(view))`.
See [shared and native examples](../../README.md#use-shared-controls).

For a browser target, import `package:native_ui/web.dart` and use
`WebHost.mount(element, build: build)` to initialize Yoga and track a DOM
host's size. See [the web backend](../native_ui_web) for more examples.

For [web hot reload](../../README.md#web-hot-reload), pass `debug: true`
and a named builder to `WebHost.mount` when using `webdev serve --web-hot-reload`.
The host calls `reassemble()` after the compiler patches the running code.
Use stable keys for edits and focus. Read `host.root` after a rebuild
because the old tree and its listeners are disposed.

## Layout

`Yoga.initialize()` loads Yoga and registers the default for
`NativeElement.root()`. The Apple and browser hosts use `YogaLayoutEngine`.
For a shared builder, use `package:native_ui_core/tree.dart` and the
engine-neutral `element.style` setters. Dot shorthand such as
`..flexDirection = .row` works across hosts. Replace explicit Yoga enums
with their layout counterparts, such as `LayoutFlexDirection.row`.
For Yoga-only properties, use `element.style.yoga`, for example
`element.style.yoga.positionType = .absolute`. Keep tree ownership with
`NativeElement` when using this accessor.

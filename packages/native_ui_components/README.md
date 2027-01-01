# native_ui_components

Build a tree of immutable Dart widgets for AppKit, UIKit, DOM or Flutter.
The package depends only on `native_ui_core`. The host supplies the control
renderer and layout engine. Use [native_ui_signals](../native_ui_signals)
when you want reactive bindings.

## Local state

```dart
import 'package:native_ui_components/native_ui_components.dart';

class Volume extends StatefulWidget {
  const Volume({super.key});

  @override
  State<Volume> createState() => _VolumeState();
}

class _VolumeState extends State<Volume> {
  double volume = 0.65;

  @override
  Widget build(BuildContext context) => Column(
    padding: 24,
    gap: 12,
    children: [
      Text('Volume ${(volume * 100).round()}%'),
      Slider(value: volume, onChanged: (v) => setState(() => volume = v)),
      ProgressBar(value: volume),
      Button('Reset', onPressed: () => setState(() => volume = 0.65)),
    ],
  );
}

void buildVolume(NativeElement root) => const Volume().mount(root);
```

Pass `buildVolume` as the `build` callback of `runNativeUi`, `WebHost.mount`
or Flutter's `NativeUiHost`. Keep a named builder for hot reload. Import
host packages with a prefix to distinguish their low-level controls from widgets.

Use `Component` (also named `StatelessWidget` or `StatelessComponent`) for
composition and `StatefulWidget` (also named `StatefulComponent`) for local
state. Both return one widget without creating an intermediate view.
`State` provides `initState`, `didUpdateWidget`, `build`, `mounted` and
`dispose`. Use `context.findAncestorStateOfType<T>()` or
`context.findAncestorWidgetOfExactType<T>()` to look up an ancestor.

## What happens on an update

- `setState` runs the mutation synchronously and builds that component's subtree.
  Keep builds free of side effects. Passing the same immutable widget instance
  skips its update.
- The tree matches siblings by key and type, or type and position for
  unkeyed widgets. Give dynamic rows stable, unique sibling keys. Moving a row
  preserves its state and controls. Removing it disposes both.
- Compatible text and value changes patch the existing native views. A changed
  constructor option such as a slider range, placeholder or label font size
  replaces that view. Unchanged input values leave user edits alone.
- `restorationId` is separate from the sibling key. It is the host-wide string
  used by `NativeElement.rebuilt` to restore edited controls across a full host
  reload. Local `State` instances are recreated on that reload. Keep longer-lived
  models outside the builder.
- A host owns its mounted trees. For imperative integration, keep the
  `ComponentTree` returned by `widget.mount(parent)`. Use `tree.update(nextWidget)`
  to reconcile the root or `tree.dispose()` to remove it early. Manage the
  descendants through the tree so it can keep state and subscriptions in sync.

## Responsive components

Use `Column`, `Row`, `Container`, `Padding`, `SizedBox` and `Expanded`.
Padding and gaps are in logical points. Percentage sizes use 0–100.
A `LayoutBuilder` receives its local bounds from the host. Supply a stable
parent size so the returned widget does not determine its own breakpoint.

```dart
LayoutBuilder(
  height: 100,
  builder: (context, bounds) => Container(
    direction: bounds.maxWidth < 480 ? .column : .row,
    gap: 8,
    children: const [
      Text('Username'),
      TextField(key: 'name', restorationId: 'account.name'),
    ],
  ),
)
```

## Control catalog

Use the built-in widgets for common controls. `NativeControl<T>` accepts a
factory for any existing core control. Import `package:native_ui_core/tree.dart`
as `ui` in the following example. Forward the native event to `emit` so
the retained control always calls the latest widget callback.

```dart
NativeControl<int>(
  (emit) => ui.DiscreteSlider(divisions: 8, value: 3, onChanged: emit),
  onChanged: (step) => print('Selected step $step'),
)
```

For a reusable typed adapter, extend `ControlWidget<T>` and implement
`describe`. See [the control widgets](lib/src/controls.dart).

## Native view configuration

Use `widget.onMount((element) => element.style.height = 32)` to configure
a host view without inserting a container. The callback runs once per
native output, including replacements when construction options change.
An ordinary value update keeps the existing view. Register any cleanup
with `element.onDispose`. Use widget properties for changing styles.

## Binding a single value

`BoundText` and `BoundControl<T>` accept a subscription function that emits
the current value synchronously and returns a cancellation callback. The
tree cancels that subscription on rebinding or unmount. Later emissions
update the existing leaf directly. A parent rebuild can still change
the font, control options, event handler or restoration ID. See
[native_ui_signals](../native_ui_signals) for a ready-to-use adapter.

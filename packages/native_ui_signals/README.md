# native_ui_signals

Adds synchronous [signals_core](https://pub.dev/packages/signals_core)
bindings to [native_ui_components](../native_ui_components). The package
exports the widget API and the common signal functions. It works without
the Flutter SDK.

```dart
import 'package:native_ui_signals/native_ui_signals.dart';

final volume = signal(0.65);
final muted = signal(false);
final output = computed(() => muted.value ? 0.0 : volume.value);

class VolumeSettings extends Component {
  const VolumeSettings({super.key});

  @override
  Widget build(BuildContext context) => Column(
    padding: 24,
    gap: 12,
    children: [
      SignalText(() => 'Output ${(output.value * 100).round()}%'),
      SignalSlider(volume),
      SignalProgressBar(output),
      SignalToggle(muted),
      Watch((_) => Button(
        muted.value ? 'Unmute' : 'Mute',
        onPressed: () => muted.value = !muted.value,
      )),
    ],
  );
}

void buildSettings(NativeElement root) => const VolumeSettings().mount(root);
```

A `Watch` tracks the signals read by its builder. It reconciles only its own
output when a dependency changes, including when a branch starts reading a
different signal. Keep reads inside `Watch` or a binding. A regular component
build does not register subscriptions.

`SignalSlider`, `SignalToggle` and `SignalTextField` bind in both directions.
`SignalProgressBar` accepts a read-only or computed signal. `SignalText`
accepts a function for formatting reactive text. Each binding writes directly
to its retained label or control when the value changes. Use `batch` to
group related writes.

Use `SignalControl` for other controls with a fixed configuration. Pass the
initial value to the control and forward user edits to `emit`. The optional
`onChanged` runs after the edit reaches the signal. Programmatic changes
leave this callback alone.

```dart
final count = signal(3.0);
final counter = SignalControl<double>(
  count,
  (initial, emit) => Stepper(value: initial, max: 20, onChanged: emit),
  onChanged: (value) => print('Selected ${value.toInt()}'),
);
```

The control factory runs on mount and when its parent supplies a new
configuration. Use `Watch` for dynamic options such as a slider range,
a filtered list of choices, or switching between different widgets.

The component tree cancels subscriptions on removal, on replacement and
when the host disposes the tree. You own the signal objects. Keep models
outside the builder for state-preserving host reloads, or create them in
`initState` and dispose them in `State.dispose` for component-local lifetime.

## Run the macOS example

From the repository root on a [supported Zero host](../native_ui_zero), run

```sh
dart pub get
dart run examples/components/bin/main.dart --debug
```

The [volume example](../../examples/components/lib/volume.dart) combines
signal bindings with `setState` for the preset list. Try moving the slider,
muting, and selecting a preset. The model retains the volume and mute values
when you save the file. The local preset expansion state resets on host reload.

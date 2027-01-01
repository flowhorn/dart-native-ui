import 'package:native_ui_signals/native_ui_signals.dart';

// The model outlives a host rebuild. Each mounted Watch owns its subscription.
final volume = signal(0.65);
final muted = signal(false);
final output = computed(() => muted.value ? 0.0 : volume.value);

class VolumeSettings extends Component {
  const VolumeSettings({super.key});

  @override
  Widget build(BuildContext context) => Column(
    padding: 24,
    gap: 16,
    children: [
      Row(
        children: [
          const Expanded(child: Text('Output', fontSize: 24)),
          SignalText(
            () => muted.value ? 'Muted' : '${(output.value * 100).round()}%',
            fontSize: 20,
          ),
        ],
      ),
      SignalSlider(volume),
      SignalProgressBar(output),
      Row(
        children: [
          const Expanded(child: Text('Mute')),
          SignalToggle(muted),
        ],
      ),
      const Presets(),
    ],
  );
}

// Local component state and signal bindings can be used together.
class Presets extends StatefulWidget {
  const Presets({super.key});
  @override
  State<Presets> createState() => _PresetsState();
}

class _PresetsState extends State<Presets> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) => Column(
    gap: 12,
    children: [
      Row(
        gap: 8,
        children: [
          Button(
            expanded ? 'Hide presets' : 'Show presets',
            onPressed: () => setState(() => expanded = !expanded),
          ),
          Button('Reset', onPressed: () => select(0.65)),
        ],
      ),
      if (expanded)
        Row(
          gap: 8,
          children: [
            for (final percent in [25, 50, 75, 100])
              Button('$percent%', key: percent, onPressed: () => select(percent / 100)),
          ],
        ),
    ],
  );

  void select(double next) => batch(() {
    muted.value = false;
    volume.value = next;
  });
}

import 'package:native_ui_components_example/volume.dart';
import 'package:native_ui_zero/native_ui_zero.dart' as host;
import 'package:native_ui_signals/native_ui_signals.dart';

void check(bool condition, String reason) {
  if (!condition) throw StateError(reason);
}

Future<void> main() {
  final reverse = signal(false);
  return host.runNativeUi(
    title: 'Component checks',
    height: 480,
    build: (root) {
      const VolumeSettings().mount(root);
      Watch(
        (_) => Column(
          children: [
            for (final name in reverse.value ? ['B', 'A'] : ['A', 'B'])
              TextField(key: name, restorationId: name, placeholder: name),
          ],
        ),
      ).mount(root);
    },
    onReady: (window) {
      final panel = window.root.children.first;
      final slider = panel.children[1] as host.ControlElement<double>;
      final meter = panel.children[2] as host.ControlElement<double>;
      final presets = panel.children.last;
      final show = presets.children.first.children.first;
      show.view.activate();
      check(presets.children.length == 2, 'Preset controls did not mount');
      presets.children.last.children.first.view.activate();
      check(slider.value == 0.25 && meter.value == 0.25, 'Preset did not propagate');
      muted.value = true;
      check(meter.value == 0 && slider.value == 0.25, 'Mute changed the slider');
      presets.children.first.children.last.view.activate();
      check(slider.value == 0.65 && meter.value == 0.65, 'Reset did not propagate');
      show.view.activate();
      check(presets.children.length == 1 && panel.children[1] == slider, 'Lost retained state');
      final field = window.root.keyedControls['A']!;
      field.value = 'Draft';
      reverse.value = true;
      final fields = window.root.children.last.children;
      check(fields.last == field && field.value == 'Draft', 'Reordering lost the field');
      check(fields.first.frame.top < field.frame.top, 'Reordering did not update layout');
      print('Volume, presets, synchronous signals and keyed fields passed.');
      window.close();
    },
  );
}

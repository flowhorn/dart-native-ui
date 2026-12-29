import 'package:native_ui_zero/native_ui_zero.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() => runNativeUi(
  title: 'Control checks',
  height: 550,
  build: (root) {
    root.style
      ..gap = 8
      ..alignItems = .center;

    void roundTrip<T>(Control<T> spec, T next) {
      final control = root.control(spec);
      check(control.value == spec.initial, 'Initial ${spec.kind}');
      control.value = next;
      check(control.value == next, 'Update ${spec.kind}');
    }

    roundTrip(const TextField(), 'Zoë 🌲');
    roundTrip(const SecureField(), 'abc');
    roundTrip(const SearchField(), 'Arts');
    roundTrip(const Toggle(), true);
    roundTrip(Stepper(value: 3), 9.0);
    roundTrip(SegmentedControl(['A', 'B']), 1);
    roundTrip(Picker(['A', 'B']), 1);
    roundTrip(DatePicker(value: DateTime(2026, 1, 1)), DateTime(2026, 6, 30));
    roundTrip(const ActivityIndicator(), false);
    roundTrip(const SymbolImage('heart'), 'star');
    roundTrip(Slider(min: -10, max: 10, value: 0), 7.0);
    roundTrip(ProgressBar(value: 0.1), 0.75);
  },
  onReady: (window) {
    for (final element in window.root.children) {
      final frame = element.frame;
      check(frame.width > 0 && frame.height > 0, 'Invalid control frame $frame');
    }
    print('All controls measured and values round-tripped.');
    window.close();
  },
);

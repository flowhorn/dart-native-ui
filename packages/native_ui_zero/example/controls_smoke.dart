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
    final slider = root.control(Slider(min: -10, max: 10, value: 0));
    final bar = root.control(ProgressBar());
    final percent = root.label('0%')..style.width = 52;
    slider.linkProgress(bar, percent: percent);
    check(bar.value == .5, 'Initial link');
    for (var i = 0; i <= 100; i++) {
      slider.value = (i / 5) - 10;
      check((bar.value - i / 100).abs() < .00001, 'Synchronous update $i');
    }
  },
  onReady: (window) {
    for (final element in window.root.children) {
      final frame = element.frame;
      check(frame.width > 0 && frame.height > 0, 'Invalid control frame $frame');
    }
    print('All controls measured, values round-tripped and 101 slider updates synchronized.');
    window.close();
  },
);

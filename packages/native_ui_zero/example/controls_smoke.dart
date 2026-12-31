import 'package:native_ui_zero/native_ui_zero.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() => runNativeUi(
  title: 'Control checks',
  width: 650,
  height: 680,
  build: (root) {
    root.style
      ..gap = 4
      ..flexWrap = .wrap
      ..alignItems = .center;

    void roundTrip<T>(Control<T> spec, T next) {
      final control = root.control(spec);
      check(control.value == spec.initial, 'Initial ${spec.kind}');
      control.value = next;
      check(control.value == next, 'Update ${spec.kind}');
    }

    roundTrip(RadioGroup(['A', 'B']), 1);
    roundTrip(ListBox(['A', 'B']), 1);
    roundTrip(MenuButton('Share', ['Mail', 'Notes']), 1);
    roundTrip(ComboBox(['Red', 'Blue']), 'Green');
    roundTrip(Calendar(value: DateTime(2026, 1, 1)), DateTime(2026, 6, 1));
    roundTrip(const SelectableText('First'), 'Second');
    roundTrip(const ToggleButton('Pin'), true);
    roundTrip(const DisclosureButton(), true);
    roundTrip(DiscreteSlider(divisions: 5), 3);
    roundTrip(LevelIndicator(), 0.75);
    for (final style in ButtonStyle.values) {
      roundTrip(ActionButton('Save', style: style, onPressed: () {}), 'Done');
    }
    roundTrip(IconButton('star', label: 'Star', onPressed: () {}), 'heart');
    for (final hint in AutofillHint.values) {
      roundTrip(AutofillField(hint), 'Test');
    }
    roundTrip(const TextField(), 'Zoë 🌲\u0000after');
    roundTrip(const SecureField(), 'abc');
    roundTrip(const SearchField(), 'Arts');
    roundTrip(const TextArea(), 'First line\nSecond line');
    roundTrip(const UsernameField(), 'harper');
    roundTrip(const EmailField(), 'hello@example.com');
    roundTrip(const UrlField(), 'https://example.com');
    roundTrip(const PhoneField(), '+1 555 0100');
    roundTrip(const PostalCodeField(), '01912');
    roundTrip(const OneTimeCodeField(), '000123');
    roundTrip(const IntegerField(), '-12');
    roundTrip(const DecimalField(), '12.30');
    roundTrip(const Checkbox(), true);
    roundTrip(Rating(value: 2), 5);
    roundTrip(PageControl(pages: 4), 2);
    roundTrip(ColorWell(value: 0xFFA933), 0x1042CF);
    roundTrip(TimePicker(value: DateTime(2026, 2, 1, 8)), DateTime(2026, 2, 1, 13, 30));
    roundTrip(DateTimePicker(value: DateTime(2026, 1)), DateTime(2026, 6, 30, 12));
    roundTrip(Sidebar(['One', 'Two'], icons: ['star', 'heart']), 1);
    roundTrip(NavigationBar('Library'), 'Books');
    roundTrip(TabBar(['Library', 'Settings']), 1);
    roundTrip(const Toggle(), true);
    roundTrip(Stepper(value: 3), 9.0);
    roundTrip(SegmentedControl(['A', 'B']), 1);
    roundTrip(Picker(['A', 'B']), 1);
    roundTrip(DatePicker(value: DateTime(2026, 1, 1)), DateTime(2026, 6, 30));
    roundTrip(const ActivityIndicator(), false);
    roundTrip(const SymbolImage('heart'), 'star');
    roundTrip(Slider(min: -10, max: 10, value: 0), -1.23456789012345);
    roundTrip(ProgressBar(value: 0.1), 0.75);

    var events = 0;
    final slider = root.control(Slider(onChanged: (_) => events++));
    slider.value = 0.5;
    for (final invalid in [double.nan, double.infinity, -1.0, 1.1]) {
      try {
        slider.value = invalid;
        throw StateError('Accepted invalid slider value $invalid');
      } on RangeError {
        check(slider.value == 0.5, 'Invalid write changed slider');
      }
    }
    check(events == 0, 'Programmatic writes fired onChanged');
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

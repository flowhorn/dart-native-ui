import 'package:native_ui/native_ui.dart';
import 'package:test/test.dart';

void main() {
  test('range definitions and values fail before crossing the native boundary', () {
    expect(() => Slider(min: 5, max: 5), throwsArgumentError);
    expect(() => Slider(value: double.nan), throwsRangeError);
    expect(() => Stepper(step: 0), throwsArgumentError);
    expect(() => ProgressBar().validate(1.1), throwsRangeError);
    expect(Slider(min: 10, max: 20).initial, 10);
  });

  test('selection indices refer to an immutable snapshot', () {
    final labels = ['One', 'Two'];
    final picker = Picker(labels, selection: 1);
    labels.clear();
    expect(picker.items, ['One', 'Two']);
    expect(() => picker.validate(2), throwsRangeError);
    expect(() => SegmentedControl([]), throwsRangeError);
  });

  test('navigation, color, rating and page values stay in range', () {
    expect(() => TabBar([]), throwsRangeError);
    expect(() => Sidebar(['A', 'B'], icons: ['a']), throwsArgumentError);
    expect(() => PageControl(pages: 0), throwsArgumentError);
    expect(() => PageControl(pages: 2, selection: 2), throwsRangeError);
    expect(() => ColorWell(value: 0x1000000), throwsRangeError);
    expect(() => Rating(value: 6), throwsRangeError);
    final icons = ['house'];
    final sidebar = Sidebar(['Home'], icons: icons);
    icons.clear();
    expect(sidebar.icons, ['house']);
  });

  test('text input purposes keep editing values as strings', () {
    expect(const DecimalField(value: '12.30').initial, '12.30');
    expect(const IntegerField(value: '-').initial, '-');
    expect(const OneTimeCodeField(value: '0031').initial, '0031');
    expect(const EmailField().options['purpose'], 'email');
    expect(const PhoneField().options['purpose'], 'phone');
    expect(const TextField().options, {'placeholder': ''});
  });

  test('extended controls reject invalid initial and restored values', () {
    expect(() => MenuButton('Actions', []), throwsRangeError);
    expect(() => RadioGroup(['A'], selection: 2), throwsRangeError);
    expect(() => ListBox(['A']).validate(-1), throwsRangeError);
    expect(() => ComboBox([]), throwsArgumentError);
    expect(() => LevelIndicator(value: double.nan), throwsRangeError);
    expect(() => DiscreteSlider(divisions: 0), throwsRangeError);
    expect(() => DiscreteSlider(divisions: 5).validate(6), throwsRangeError);
    expect(AutofillField(.addressCity).options['purpose'], 'addressCity');
  });
}

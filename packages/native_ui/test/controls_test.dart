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
}

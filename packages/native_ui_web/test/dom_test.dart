@TestOn('browser')
library;

import 'package:native_ui_web/native_ui_web.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as dom;

void main() {
  late WebPlatform kit;
  setUp(() => kit = WebPlatform());

  test('all shared controls create measurable DOM views and release resources', () {
    final date = DateTime(2026, 6, 18, 9, 30);
    const choices = ['A', 'B'];
    final specs = <Control<Object?>>[
      const Toggle(),
      const Checkbox(),
      ColorWell(),
      Rating(),
      PageControl(pages: 3),
      Slider(),
      Stepper(),
      ProgressBar(),
      const ActivityIndicator(),
      const TextField(),
      const SecureField(),
      const SearchField(),
      const TextArea(),
      const UsernameField(),
      const EmailField(),
      const PhoneField(),
      const UrlField(),
      const PostalCodeField(),
      const OneTimeCodeField(),
      const IntegerField(),
      const DecimalField(),
      SegmentedControl(choices),
      Picker(choices),
      DatePicker(value: date),
      TimePicker(value: date),
      DateTimePicker(value: date),
      const SymbolImage('heart'),
      TabBar(choices),
      NavigationBar('Back'),
      Sidebar(choices),
      ListBox(choices),
      RadioGroup(choices),
      MenuButton('Open', choices),
      ComboBox(choices),
      Calendar(value: date),
      ActionButton('Go', onPressed: () {}),
      IconButton('heart', label: 'Heart', onPressed: () {}),
      const ToggleButton('Pin'),
      const DisclosureButton(),
      LevelIndicator(),
      DiscreteSlider(divisions: 3),
      const SelectableText('Copy'),
      AutofillField(.name),
    ];
    expect(specs, hasLength(43));
    final lists = dom.document.querySelectorAll('datalist').length;
    for (final theme in WebTheme.values) {
      kit.theme = theme;
      for (final spec in specs) {
        final view = kit.control(spec);
        dom.document.body!.appendChild(view.element);
        expect(view.value, spec.initial);
        expect(view.intrinsicSize.width, greaterThan(0), reason: spec.kind);
        expect(view.intrinsicSize.height, greaterThan(0), reason: spec.kind);
        view.dispose();
        expect(view.element.isConnected, isFalse);
        expect(() => view.value, throwsStateError);
      }
    }
    expect(dom.document.querySelectorAll('datalist').length, lists);
  });

  test('input callbacks are synchronous and value assignments are silent', () {
    final progress = kit.control(ProgressBar());
    var calls = 0;
    final slider = kit.control(
      Slider(
        onChanged: (v) {
          calls++;
          progress.value = v;
        },
      ),
    );
    final input = slider.element as dom.HTMLInputElement;
    slider.value = 0.25;
    expect(input.value, '0.25');
    expect(calls, 0);
    for (var n = 0; n <= 100; n++) {
      input.value = '${n / 100}';
      input.dispatchEvent(dom.Event('input'));
      expect((progress.element as dom.HTMLProgressElement).value, closeTo(n / 100, 1e-6));
    }
    expect(calls, 101);
    slider.dispose();
    input.dispatchEvent(dom.Event('input'));
    expect(calls, 101);
    progress.dispose();
  });

  test('measurement does not deselect an attached radio group', () {
    final view = kit.control(RadioGroup(['A', 'B'], selection: 1));
    dom.document.body!.appendChild(view.element);
    addTearDown(view.dispose);
    final input = view.element.querySelectorAll('input').item(1)! as dom.HTMLInputElement;
    expect(input.checked, isTrue);
    expect(view.intrinsicSize.width, greaterThan(0));
    expect(input.checked, isTrue);
  });

  test('numeric edits and single choice menus keep typed values', () {
    final field = kit.control(const DecimalField());
    final input = field.element as dom.HTMLInputElement;
    for (final text in ['-', '12,', '12,30', '12,30x']) {
      input.value = text;
      input.dispatchEvent(dom.Event('input'));
    }
    expect(field.value, '12,30');
    expect(input.value, field.value);
    final events = <int>[];
    final menu = kit.control(MenuButton('Share', ['Link', 'Email'], onChanged: events.add));
    final select = menu.element as dom.HTMLSelectElement;
    select.selectedIndex = 2;
    select.dispatchEvent(dom.Event('change'));
    expect(menu.value, 1);
    expect(events, [1]);
    expect(select.selectedIndex, 0);
    expect(() => menu.value = 2, throwsRangeError);
    field.dispose();
    menu.dispose();
  });

  test('calendar navigates months, preserves the time and handles leap days', () {
    final dates = <DateTime>[];
    final calendar = kit.control(
      Calendar(value: DateTime.utc(2024, 1, 1, 14, 30), onChanged: dates.add),
    );
    void click(String label) =>
        (calendar.element.querySelector('[aria-label="$label"]')! as dom.HTMLElement).click();
    click('Next month');
    expect(dates, isEmpty);
    click('February 29, 2024');
    expect(dates.single, DateTime.utc(2024, 2, 29, 14, 30));
    calendar.dispose();
  });
}

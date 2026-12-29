import 'package:native_ui_appkit/native_ui_appkit.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

import 'gallery_samples.dart' as samples;

extension on NativeElement {
  void decorate(AppKitStyle role) => (view as AppleView).applyAppKitStyle(role);

  NativeElement row({double gap = 10}) {
    final line = container();
    line.style
      ..flexDirection = .row
      ..alignItems = .center
      ..gap = gap;
    return line;
  }

  void expand() {
    style
      ..flexBasis = 0
      ..flexGrow = 1
      ..flexShrink = 1;
  }
}

/// One retained tree keeps the pages' edits intact when navigating.
class Gallery {
  final _names = <NativeElement, List<String>>{};
  final _resetters = <void Function()>[];
  late final NativeElement _event;
  late final NativeElement _controls;
  late final NativeElement _fields;
  late final NativeElement _navigation;
  late final ControlElement<String> _symbol;
  late final ControlElement<bool> _spinner;
  late final ControlElement<double> _progress;

  bool _ready = false;
  late final NativeElement _title;
  late final NativeElement _subtitle;

  late final sidebar = Sidebar(
    ['Controls', 'Fields', 'Navigation'],
    icons: ['slider.horizontal.3', 'text.cursor', 'square.stack.3d.up'],
    onChanged: _switchPage,
  );

  void build(NativeElement root) {
    root.style
      ..setPadding(.horizontal, 26)
      ..setPadding(.vertical, 22)
      ..gap = 18;

    final header = root.row(gap: 12);
    final badge = header.container()..decorate(.accentBackground);
    badge.style
      ..width = 44
      ..height = 44
      ..alignItems = .center
      ..justifyContent = .center;
    badge.control(const SymbolImage('square.grid.2x2.fill'));
    final title = header.container()..expand();
    _title = title.label('Controls', fontSize: 23)..decorate(.heading);
    _subtitle = title.label('Selection, values and feedback', fontSize: 13)..decorate(.secondary);
    final naming = header.row(gap: 8)..expand();
    naming.style.justifyContent = .flexEnd;
    naming.label('Names', fontSize: 12).decorate(.secondary);
    naming.control(SegmentedControl(['Dart', 'AppKit', 'UIKit'], onChanged: _rename));

    _controls = _page(root);
    _selection(_section(_controls, 'checklist', 'Selection'));
    _feedback(_section(_controls, 'slider.horizontal.3', 'Values and feedback'));
    _fields = _page(root);
    _identity(_section(_fields, 'person.crop.circle', 'Contact and account'));
    _formats(_section(_fields, 'text.cursor', 'Formats and notes'));
    _fields.style.display = .none;
    _navigation = _page(root);
    _stackDemo(_section(_navigation, 'square.stack.3d.up', 'Navigation stack'));
    _tabDemo(_section(_navigation, 'rectangle.3.group', 'Tabs'));
    _navigation.style.display = .none;

    final footer = root.row();
    final live = footer.glass(cornerRadius: 19)..expand();
    live.style
      ..height = 38
      ..flexDirection = .row
      ..alignItems = .center
      ..setPadding(.horizontal, 14)
      ..gap = 9;
    live.control(const SymbolImage('waveform.path.ecg')).style
      ..width = 18
      ..height = 18;
    _event = live.label('Drag the slider or choose a symbol to try a callback.', fontSize: 13)
      ..decorate(.secondary)
      ..expand();
    _ready = true;
    final resetButton = footer.button(
      'Reset all',
      onPressed: () {
        for (final reset in _resetters) {
          reset();
        }
        _show('All controls and fields reset');
      },
    );
    resetButton.decorate(.glass);
  }

  void _switchPage(int index) {
    if (!_ready) return;
    _title.text = sidebar.items[index];
    _subtitle.text = [
      'Selection, values and feedback',
      'Contact, formats and notes',
      'Sidebar, page stack and tabs',
    ][index];
    _controls.style.display = index == 0 ? .flex : .none;
    _fields.style.display = index == 1 ? .flex : .none;
    _navigation.style.display = index == 2 ? .flex : .none;
    _show(
      [
        '14 controls  ·  Selections and feedback',
        '13 fields  ·  Edit a field to see its value here',
        'Open a folder, go back or switch tabs to see which edits are kept.',
      ][index],
    );
  }

  void _stackDemo(NativeElement panel) {
    final caption = panel.label('NavigationBar', fontSize: 12)..decorate(.secondary);
    _names[caption] = ['NavigationBar', 'NSStackView + NSButton', 'UINavigationBar'];
    panel.style.setPadding(.vertical, 16);
    panel.style.gap = 16;
    final stack = NavigationStack(
      panel,
      onChanged: (title, depth) {
        if (_ready) _show('Page $depth  ·  $title');
      },
    );
    void present(NativeElement body, String icon, String title, String detail) {
      body.style
        ..alignItems = .center
        ..justifyContent = .center
        ..gap = 12;
      body.control(SymbolImage(icon)).style
        ..width = 56
        ..height = 56;
      body.label(title, fontSize: 20).decorate(.heading);
      body.label(detail, fontSize: 13).decorate(.secondary);
    }

    void openNote() {
      stack.push('Field notes', (body) {
        present(body, 'doc.text.fill', 'Field notes', 'Page 3 of 3');
        body.button('Back to library', onPressed: stack.popToRoot);
      });
    }

    void openFolder() {
      stack.push('Research', (body) {
        present(body, 'folder.fill', 'Research', 'Page 2 of 3');
        body.button('Open field notes', onPressed: openNote);
      });
    }

    stack.push('Library', (body) {
      present(body, 'books.vertical.fill', 'Project library', 'Page 1 of 3');
      body.button('Open research folder', onPressed: openFolder);
    });
    _resetters.add(stack.popToRoot);
    panel.label('Back restores the previous page.', fontSize: 12).decorate(.secondary);
  }

  void _tabDemo(NativeElement panel) {
    final caption = panel.label('TabBar', fontSize: 12)..decorate(.secondary);
    _names[caption] = ['TabBar', 'NSSegmentedControl', 'UITabBar'];
    panel.style.setPadding(.vertical, 16);
    panel.style.gap = 16;
    final bodies = <NativeElement>[];
    void select(int selected) {
      for (final (index, body) in bodies.indexed) {
        body.style.display = index == selected ? .flex : .none;
      }
      panel.relayout();
    }

    _add(
      panel,
      TabBar(
        [for (final item in samples.destinations) item.name],
        onChanged: (i) {
          select(i);
          _show('Selected tab  ·  ${samples.destinations[i].name}');
        },
      ),
    );
    for (final item in samples.destinations) {
      final body = panel.container()..expand();
      bodies.add(body);
      body.style
        ..alignItems = .center
        ..justifyContent = .center
        ..gap = 12;
      body.control(SymbolImage(item.icon)).style
        ..width = 56
        ..height = 56;
      body.label(item.name, fontSize: 20).decorate(.heading);
      body.label(item.detail, fontSize: 13).decorate(.secondary);
      _add(
        body,
        TextField(
          placeholder: 'Note for ${item.name}',
          onChanged: (s) => _show('${item.name}  ·  ${s.runes.length} characters'),
        ),
      ).style.width = 230;
    }
    select(0);
    _resetters.add(() => select(0));
    panel.label('Each tab keeps its own note.', fontSize: 12).decorate(.secondary);
  }

  void _rename(int index) {
    for (final entry in _names.entries) {
      entry.key.text = entry.value[index];
    }
    _show(
      ['Shared Dart names', 'AppKit class names', 'UIKit names  ·  This window uses AppKit'][index],
    );
  }

  void _show(String text) => _event.text = text.replaceAll('\n', ' ');

  void _selection(NativeElement panel) {
    _add(
      _row(panel, 'SegmentedControl', 'NSSegmentedControl', 'UISegmentedControl'),
      SegmentedControl(
        samples.periods,
        selection: 1,
        onChanged: (i) => _show('Period  ·  ${samples.periods[i]}'),
      ),
      expand: true,
    );
    _add(
      _row(panel, 'PageControl', 'NSSegmentedControl', 'UIPageControl'),
      PageControl(pages: 5, selection: 1, onChanged: (i) => _show('Page ${i + 1} of 5')),
      expand: true,
    );
    _add(
      _row(panel, 'Picker', 'NSPopUpButton', 'UIButton + UIMenu'),
      Picker(
        samples.symbols.keys.toList(),
        onChanged: (i) {
          _symbol.value = samples.symbols.values.elementAt(i);
          _show('Symbol  ·  ${samples.symbols.keys.elementAt(i)}');
        },
      ),
      expand: true,
    );
    final image = _row(panel, 'SymbolImage', 'NSImageView', 'UIImageView');
    image.label('From picker', fontSize: 12).decorate(.secondary);
    _symbol = _add(image, SymbolImage(samples.symbols.values.first));
    _add(
      _row(panel, 'ColorWell', 'NSColorWell', 'UIColorWell'),
      ColorWell(
        value: 0x7464ed,
        onChanged: (rgb) =>
            _show('Color  ·  #${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}'),
      ),
    );
    _add(
      _row(panel, 'DatePicker', 'NSDatePicker', 'UIDatePicker'),
      DatePicker(value: samples.date, onChanged: (d) => _show('Date  ·  ${_date(d)}')),
    );
    _add(
      _row(panel, 'TimePicker', 'NSDatePicker', 'UIDatePicker'),
      TimePicker(value: samples.date, onChanged: (d) => _show('Time  ·  ${_time(d)}')),
    );
  }

  String _date(DateTime d) => d.toIso8601String().substring(0, 10);
  String _time(DateTime d) => d.toIso8601String().substring(11, 16);

  void _feedback(NativeElement panel) {
    final toggle = _row(panel, 'Toggle', 'NSSwitch', 'UISwitch');
    toggle.label('Run spinner', fontSize: 12).decorate(.secondary);
    _add(
      toggle,
      Toggle(
        value: true,
        onChanged: (on) {
          _spinner.value = on;
          _show(on ? 'Activity started' : 'Activity stopped');
        },
      ),
    );
    _spinner = _add(
      _row(panel, 'ActivityIndicator', 'NSProgressIndicator', 'UIActivityIndicatorView'),
      const ActivityIndicator(),
    );
    final check = _row(panel, 'Checkbox', 'NSButton', 'UIButton');
    final status = _readout(check, 'Unchecked');
    _add(
      check,
      Checkbox(
        onChanged: (checked) {
          status.text = checked ? 'Checked' : 'Unchecked';
          _show(checked ? 'Checkbox selected' : 'Checkbox cleared');
        },
      ),
    );
    final step = _row(panel, 'Stepper', 'NSStepper', 'UIStepper');
    final count = _readout(step, '3');
    _add(
      step,
      Stepper(
        value: 3,
        max: 20,
        onChanged: (n) {
          count.text = n.toInt().toString();
          _show('Stepper  ·  ${n.toInt()} of 20');
        },
      ),
    );
    _add(
      _row(panel, 'Rating', 'NSLevelIndicator', 'UISegmentedControl'),
      Rating(value: 4, onChanged: (n) => _show('Rating  ·  $n of 5')),
    );
    final slider = _row(panel, 'Slider', 'NSSlider', 'UISlider');
    late NativeElement percent;
    _add(
      slider,
      Slider(
        value: 0.65,
        onChanged: (v) {
          _progress.value = v;
          final value = '${(100 * v).round()}%';
          percent.text = value;
          _show('Progress  ·  $value');
        },
      ),
      expand: true,
    );
    percent = _readout(slider, '65%')..style.width = 42;
    _progress = _add(
      _row(panel, 'ProgressBar', 'NSProgressIndicator', 'UIProgressView'),
      ProgressBar(value: 0.65),
      expand: true,
    );
  }

  void _identity(NativeElement panel) {
    void field(String name, Field spec) {
      _add(
        _row(panel, name, spec is SecureField ? 'NSSecureTextField' : 'NSTextField', 'UITextField'),
        spec,
        expand: true,
      );
    }

    field('TextField', TextField(placeholder: 'Full name', onChanged: (s) => _show('Name  ·  $s')));
    field(
      'UsernameField',
      UsernameField(placeholder: 'Username', onChanged: (s) => _show('Username  ·  $s')),
    );
    field(
      'EmailField',
      EmailField(placeholder: 'you@example.com', onChanged: (s) => _show('Email  ·  $s')),
    );
    field(
      'PhoneField',
      PhoneField(placeholder: '+1 555 0100', onChanged: (s) => _show('Phone  ·  $s')),
    );
    field(
      'UrlField',
      UrlField(placeholder: 'https://example.com', onChanged: (s) => _show('URL  ·  $s')),
    );
    field(
      'SecureField',
      SecureField(
        placeholder: 'Password',
        onChanged: (s) => _show('Password  ·  ${s.runes.length} characters'),
      ),
    );
    field(
      'OneTimeCodeField',
      OneTimeCodeField(
        placeholder: 'Verification code',
        onChanged: (s) => _show('Verification code  ·  ${s.runes.length} characters'),
      ),
    );
  }

  void _formats(NativeElement panel) {
    _add(
      _row(panel, 'SearchField', 'NSSearchField', 'UISearchBar'),
      SearchField(
        placeholder: 'Find a symbol',
        onChanged: (text) {
          final hits = samples.symbols.keys.where(
            (s) => s.toLowerCase().contains(text.toLowerCase()),
          );
          _show(
            text.isEmpty
                ? 'Search cleared'
                : hits.isEmpty
                ? 'No matching symbols'
                : hits.join('  ·  '),
          );
        },
      ),
      expand: true,
    );
    _add(
      _row(panel, 'PostalCodeField', 'NSTextField', 'UITextField'),
      PostalCodeField(placeholder: 'Postal code', onChanged: (s) => _show('Postal code  ·  $s')),
      expand: true,
    );
    _add(
      _row(panel, 'IntegerField', 'NSTextField', 'UITextField'),
      IntegerField(placeholder: 'Whole number', onChanged: (s) => _show('Integer  ·  $s')),
      expand: true,
    );
    _add(
      _row(panel, 'DecimalField', 'NSTextField', 'UITextField'),
      DecimalField(placeholder: '0.00', onChanged: (s) => _show('Decimal  ·  $s')),
      expand: true,
    );
    _add(
      _row(panel, 'DateTimePicker', 'NSDatePicker', 'UIDatePicker'),
      DateTimePicker(
        value: samples.date,
        onChanged: (d) => _show('Date and time  ·  ${_date(d)}   ${_time(d)}'),
      ),
    );
    final notes = _row(panel, 'TextArea', 'NSTextView', 'UITextView');
    notes.style.flexGrow = 2;
    _add(
      notes,
      TextArea(
        value: samples.notes,
        onChanged: (s) => _show('Notes  ·  ${s.runes.length} characters'),
      ),
      expand: true,
    );
  }

  ControlElement<T> _add<T>(NativeElement row, Control<T> spec, {bool expand = false}) {
    final element = row.control(spec);
    if (expand) {
      row.children.first.style.flexGrow = 0;
      element.expand();
    }
    _resetters.add(() => element.value = spec.initial);
    return element;
  }

  NativeElement _readout(NativeElement row, String initial) {
    final element = row.label(initial)..decorate(.number);
    _resetters.add(() => element.text = initial);
    return element;
  }

  NativeElement _page(NativeElement root) {
    final page = root.row(gap: 20)..expand();
    page.style.alignItems = .stretch;
    return page;
  }

  NativeElement _section(NativeElement page, String icon, String name) {
    final column = page.container()..expand();
    column.style.gap = 10;
    final heading = column.row(gap: 7);
    heading.control(SymbolImage(icon)).style
      ..width = 18
      ..height = 18;
    heading.label(name, fontSize: 15).decorate(.heading);
    final panel = column.container()..decorate(.panel);
    panel.style
      ..flexGrow = 1
      ..setPadding(.horizontal, 16)
      ..setPadding(.vertical, 4);
    return panel;
  }

  NativeElement _row(NativeElement panel, String name, String mac, String ios) {
    if (panel.children.isNotEmpty) {
      final line = panel.container()..decorate(.separator);
      line.style.height = 1;
    }
    final row = panel.row(gap: 8)..expand();
    row.style.justifyContent = .flexEnd;
    final label = row.label(name, fontSize: 13);
    _names[label] = [name, mac, ios];
    label.style
      ..minWidth = 150
      ..flexGrow = 1;
    return row;
  }
}

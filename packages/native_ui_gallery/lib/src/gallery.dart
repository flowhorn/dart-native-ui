import 'package:native_ui_core/tree.dart';

import 'gallery_style.dart';
import 'gallery_samples.dart' as samples;
import 'gallery_index.g.dart';

part 'gallery_extras.dart';

const _web = bool.fromEnvironment('dart.library.js_interop');

extension on NativeElement {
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
  Gallery({this.decorateView, this.markStatus});
  final void Function(NativeView, GalleryStyle)? decorateView;
  final void Function(NativeView)? markStatus;
  _Body? _body;
  late final sidebar = Sidebar(
    ['Controls', 'Fields', 'Navigation', 'Actions', 'Lists & dates', 'AutoFill', 'SDK browser'],
    icons: [
      'slider.horizontal.3',
      'text.cursor',
      'square.stack.3d.up',
      'hand.tap',
      'calendar',
      'person.text.rectangle',
      'chevron.left.forwardslash.chevron.right',
    ],
    onChanged: (index) => _body?._switchPage(index),
  );

  void build(NativeElement root) {
    final body = _Body(sidebar, this);
    body.build(root, _body);
    _body = body;
  }
}

// Each successful build owns a fresh set of native views and callbacks.
class _Body {
  _Body(this.sidebar, this.gallery);
  final Gallery gallery;
  NativeElement _styled(NativeElement element, GalleryStyle role) {
    final backend = element.platform;
    if (backend is GalleryStyling) {
      backend.decorateGalleryView(element.view, role);
    } else {
      gallery.decorateView?.call(element.view, role);
    }
    return element;
  }

  final Sidebar sidebar;
  int _pageIndex = 0;
  int _depth = 1;
  final _names = <NativeElement, List<String>>{};
  final _resetters = <void Function()>[];
  late final NativeElement _event;
  late final NativeElement _header;
  late final NativeElement _heading;
  late final NativeElement _naming;
  final _rowLabels = <NativeElement>[];
  final _pages = <NativeElement>[];
  String _selectedView = 'NSButton';
  late final ControlElement<String> _symbol;
  late final ControlElement<bool> _spinner;
  late final ControlElement<double> _progress;

  bool _ready = false;
  late final NativeElement _title;
  late final NativeElement _subtitle;

  void _layout(LayoutContext context, LayoutConstraints constraints) {
    final width = constraints.maxWidth;
    final stacked = width < 840;
    final narrow = width < 580;
    for (final page in _pages) {
      page.style.flexDirection = stacked ? .column : .row;
    }
    // The AppKit window owns its minimum size and has no scroll viewport.
    if (!_web && context.element.platform is! GalleryStyling) return;
    context.minHeight = stacked ? 1370 : 704;
    context.style
      ..setPadding(
        .horizontal,
        narrow
            ? 14
            : width < 960
            ? 24
            : 36,
      )
      ..setPadding(.vertical, narrow ? 20 : 32)
      ..gap = narrow ? 20 : 28;
    _header.style.flexWrap = narrow ? .wrap : .noWrap;
    _naming.style
      ..flexBasisPercent = narrow ? 100 : 0
      ..justifyContent = narrow ? .flexStart : .flexEnd;
    _heading.style.flexBasisPercent = narrow ? 70 : 0;
    for (final label in _rowLabels) {
      label.style
        ..minWidth = narrow ? 92 : 142
        ..minHeight = narrow ? 38 : 24;
    }
  }

  void build(NativeElement root, _Body? previous) {
    root.layoutBuilder(_layout);
    root.style
      ..setPadding(.horizontal, 26)
      ..setPadding(.vertical, 22)
      ..gap = 18;

    final header = _header = root.row(gap: 12);
    final badge = _styled(header.container(), .accentBackground);
    badge.style
      ..width = 44
      ..height = 44
      ..alignItems = .center
      ..justifyContent = .center;
    badge.control(const SymbolImage('square.grid.2x2.fill'));
    final title = _heading = header.container()..expand();
    _title = _styled(title.label('Controls', fontSize: 23), .heading);
    _subtitle = _styled(title.label('Selection, values and feedback', fontSize: 13), .secondary);
    final naming = _naming = header.row(gap: 8)..expand();
    naming.style.justifyContent = .flexEnd;
    _styled(naming.label('Names', fontSize: 12), .secondary);
    final names = naming.control(
      SegmentedControl([
        'Dart',
        'AppKit',
        'UIKit',
        if (_web && root.platform is! GalleryStyling) 'DOM',
      ], onChanged: _rename),
      key: 'names',
    );

    final controls = _page(root);
    _selection(_section(controls, 'checklist', 'Selection'));
    _feedback(_section(controls, 'slider.horizontal.3', 'Values and feedback'));
    final fields = _page(root);
    _identity(_section(fields, 'person.crop.circle', 'Contact and account'));
    _formats(_section(fields, 'text.cursor', 'Formats and notes'));

    final navigation = _page(root);
    _stackDemo(
      _section(navigation, 'square.stack.3d.up', 'Navigation stack'),
      previous?._depth ?? 1,
    );
    _tabDemo(_section(navigation, 'rectangle.3.group', 'Tabs'));
    _actions(_page(root));
    _lists(_page(root));
    _contacts(_page(root));
    _browser(_page(root), previous);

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
    _event = _styled(
      live.label('Drag the slider or choose a symbol to try a callback.', fontSize: 13),
      .secondary,
    )..expand();
    if (_web && root.platform is! GalleryStyling) gallery.markStatus?.call(_event.view);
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
    _styled(resetButton, .glass);
    if (previous != null) {
      _switchPage(previous._pageIndex);
      _rename(names.value);
      _show('Hot reloaded  ·  ${sidebar.items[_pageIndex]}');
    }
  }

  void _switchPage(int index) {
    if (!_ready) return;
    _pageIndex = index;
    _title.text = sidebar.items[index];
    _subtitle.text = [
      'Selection, values and feedback',
      'Contact, formats and notes',
      'Sidebar, page stack and tabs',
      'Buttons, menus and indicators',
      'Tables, suggestions and calendars',
      'Native contact and address hints',
      'AppKit and UIKit view bindings',
    ][index];
    for (final (i, page) in _pages.indexed) {
      page.style.display = i == index ? .flex : .none;
    }
    _pages[index].relayout();
    _show(
      [
        '14 controls  ·  Selections and feedback',
        '13 fields  ·  Edit a field to see its value here',
        'Open a folder, go back or switch tabs to see which edits are kept.',
        'Open Share or move the slider to change the capacity meter.',
        'Select a project, choose a city or set a meeting date.',
        'Each field sets a distinct native text content type.',
        'Search both SDKs for a native view and select a class to inspect its binding.',
      ][index],
    );
  }

  void _stackDemo(NativeElement panel, int depth) {
    final caption = _styled(panel.label('NavigationBar', fontSize: 12), .secondary);
    _names[caption] = ['NavigationBar', 'NSStackView + NSButton', 'UINavigationBar'];
    panel.style.setPadding(.vertical, 16);
    panel.style.gap = 16;
    final stack = NavigationStack(
      panel,
      onChanged: (title, depth) {
        _depth = depth;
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
      _styled(body.label(title, fontSize: 20), .heading);
      _styled(body.label(detail, fontSize: 13), .secondary);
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
    if (depth >= 2) openFolder();
    if (depth >= 3) openNote();
    _resetters.add(stack.popToRoot);
    _styled(panel.label('Back restores the previous page.', fontSize: 12), .secondary);
  }

  void _tabDemo(NativeElement panel) {
    final caption = _styled(panel.label('TabBar', fontSize: 12), .secondary);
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

    final tabs = _add(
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
      _styled(body.label(item.name, fontSize: 20), .heading);
      _styled(body.label(item.detail, fontSize: 13), .secondary);
      _add(
        body,
        TextField(
          placeholder: 'Note for ${item.name}',
          onChanged: (s) => _show('${item.name}  ·  ${s.runes.length} characters'),
        ),
        key: 'note.${item.name}',
      ).style.width = 230;
    }
    select(tabs.value);
    _resetters.add(() => select(0));
    _styled(panel.label('Each tab keeps its own note.', fontSize: 12), .secondary);
  }

  String _domName(String name) => switch (name) {
    'SegmentedControl' || 'TabBar' || 'PageControl' || 'Stepper' || 'Rating' => 'button group',
    'Picker' || 'MenuButton' || 'ListBox' => 'select',
    'NavigationBar' => 'nav',
    'RadioGroup' => 'input · radio',
    'ColorWell' => 'input · color',
    'DatePicker' => 'input · date',
    'TimePicker' => 'input · time',
    'DateTimePicker' => 'input · datetime-local',
    'Calendar' => 'button grid',
    'Slider' || 'DiscreteSlider' => 'input · range',
    'LevelIndicator' => 'meter',
    'Toggle' || 'Checkbox' => 'input · checkbox',
    'SymbolImage' => 'svg',
    'ProgressBar' => 'progress',
    'ActivityIndicator' || 'SelectableText' => 'span',
    'ComboBox' => 'input + datalist',
    'TextArea' => 'textarea',
    'EmailField' => 'input · email',
    'SecureField' => 'input · password',
    'PhoneField' => 'input · tel',
    'UrlField' => 'input · url',
    'SearchField' => 'input · search',
    _ => name.contains('Button') ? 'button' : 'input · text',
  };

  void _rename(int index) {
    for (final entry in _names.entries) {
      entry.key.text = index == 3 ? _domName(entry.value.first) : entry.value[index];
    }
    _show(
      [
        'Shared Dart names',
        'AppKit class names',
        'UIKit class names',
        'Browser DOM elements',
      ][index],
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
    _styled(image.label('From picker', fontSize: 12), .secondary);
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
    _styled(toggle.label('Run spinner', fontSize: 12), .secondary);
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
    final checkbox = _add(
      check,
      Checkbox(
        onChanged: (checked) {
          status.text = checked ? 'Checked' : 'Unchecked';
          _show(checked ? 'Checkbox selected' : 'Checkbox cleared');
        },
      ),
    );
    if (checkbox.value) status.text = 'Checked';
    final step = _row(panel, 'Stepper', 'NSStepper', 'UIStepper');
    final count = _readout(step, '3');
    final stepper = _add(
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
    count.text = stepper.value.toInt().toString();
    _add(
      _row(panel, 'Rating', 'NSLevelIndicator', 'UISegmentedControl'),
      Rating(value: 4, onChanged: (n) => _show('Rating  ·  $n of 5')),
    );
    final slider = _row(panel, 'Slider', 'NSSlider', 'UISlider');
    late NativeElement percent;
    final position = _add(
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
    percent.text = '${(100 * position.value).round()}%';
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

  ControlElement<T> _add<T>(
    NativeElement row,
    Control<T> spec, {
    bool expand = false,
    String? key,
  }) {
    final element = row.control(spec, key: key ?? spec.runtimeType.toString());
    if (expand) {
      row.children.first.style.flexGrow = 0;
      if (_web || row.platform is GalleryStyling) row.children.first.style.maxWidthPercent = 46;
      element.expand();
    }
    if ((_web || row.platform is GalleryStyling) && spec is DateTimePicker) {
      element.style.flexShrink = 1;
    }
    _resetters.add(() => element.value = spec.initial);
    return element;
  }

  NativeElement _readout(NativeElement row, String initial) {
    final element = _styled(row.label(initial), .number);
    _resetters.add(() => element.text = initial);
    return element;
  }

  NativeElement _page(NativeElement root) {
    final page = root.row(gap: 20)..expand();
    if (_pages.isNotEmpty) page.style.display = .none;
    _pages.add(page);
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
    _styled(heading.label(name, fontSize: 15), .heading);
    final panel = _styled(column.container(), .panel);
    panel.style
      ..flexGrow = 1
      ..setPadding(.horizontal, _web ? 18 : 16)
      ..setPadding(.vertical, 4);
    return panel;
  }

  NativeElement _row(NativeElement panel, String name, String mac, String ios) {
    if (panel.children.isNotEmpty) {
      final line = _styled(panel.container(), .separator);
      line.style.height = 1;
    }
    final row = panel.row(gap: 8)..expand();
    row.style.justifyContent = .flexEnd;
    final label = row.label(name, fontSize: 13);
    _names[label] = [name, mac, ios];
    _rowLabels.add(label);
    if (_web || row.platform is GalleryStyling) label.style.flexShrink = 1;
    label.style
      ..minWidth = 150
      ..flexGrow = 1;
    return row;
  }
}

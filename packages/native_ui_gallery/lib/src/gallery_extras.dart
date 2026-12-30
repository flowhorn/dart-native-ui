part of 'gallery.dart';

extension _MoreControls on _Body {
  void _actions(NativeElement page) {
    final buttons = _section(page, 'hand.tap', 'Button styles');
    for (final (style, title, symbol) in [
      (ButtonStyle.plain, 'Learn more', 'arrow.up.right'),
      (ButtonStyle.bordered, 'Duplicate', 'doc.on.doc'),
      (ButtonStyle.filled, 'Continue', 'arrow.right'),
      (ButtonStyle.glass, 'Favorite', 'heart'),
    ]) {
      _add(
        _row(
          buttons,
          'ActionButton · ${style.name}',
          'NSButton · ${style.name}',
          'UIButton · ${style.name}',
        ),
        ActionButton(
          title,
          style: style,
          symbol: symbol,
          onPressed: () => _show('Pressed  ·  $title'),
        ),
        key: 'action.${style.name}',
      );
    }
    _add(
      _row(buttons, 'IconButton', 'NSButton', 'UIButton'),
      IconButton('paperplane.fill', label: 'Send', onPressed: () => _show('Pressed  ·  Send')),
    );
    _add(
      _row(buttons, 'ToggleButton', 'NSButton', 'UIButton'),
      ToggleButton('Pin', onChanged: (v) => _show(v ? 'Pinned' : 'Unpinned')),
    );
    _add(
      _row(buttons, 'MenuButton', 'NSPopUpButton', 'UIButton + UIMenu'),
      MenuButton(
        'Share',
        samples.sharing,
        onChanged: (i) => _show('Share  ·  ${samples.sharing[i]}'),
      ),
    );

    final panel = _section(page, 'dial.medium', 'Options and capacity');
    final radio = _row(panel, 'RadioGroup', 'NSStackView + NSButton', 'UIStackView + UIButton');
    radio.style.flexGrow = 2;
    _add(
      radio,
      RadioGroup(
        samples.priorities,
        selection: 1,
        onChanged: (i) => _show('Priority  ·  ${samples.priorities[i]}'),
      ),
    );
    final disclosure = _row(panel, 'DisclosureButton', 'NSButton', 'UIButton');
    final status = _readout(disclosure, 'Details hidden');
    final toggle = _add(
      disclosure,
      DisclosureButton(
        onChanged: (show) {
          status.text = show ? 'Details visible' : 'Details hidden';
          _show(show ? 'Use the slider to change the capacity meter.' : 'Collapsed');
        },
      ),
    );
    if (toggle.value) status.text = 'Details visible';
    late ControlElement<double> meter;
    final slider = _add(
      _row(panel, 'DiscreteSlider', 'NSSlider', 'UISlider'),
      DiscreteSlider(
        divisions: 10,
        value: 6,
        onChanged: (i) {
          meter.value = i / 10;
          _show('Capacity  ·  ${i * 10}%');
        },
      ),
      expand: true,
    );
    meter = _add(
      _row(panel, 'LevelIndicator', 'NSLevelIndicator', 'UIProgressView'),
      LevelIndicator(value: 0.6),
      expand: true,
    );
    meter.value = slider.value / 10;
    _add(
      _row(panel, 'SelectableText', 'NSTextField', 'UITextView'),
      const SelectableText('Select and copy me'),
    );
  }

  void _lists(NativeElement page) {
    final panel = _section(page, 'list.bullet', 'Projects');
    panel.style
      ..gap = 14
      ..setPadding(.vertical, 16);
    _caption(panel, 'ListBox', 'NSTableView', 'UITableView');
    final list = _add(
      panel,
      ListBox(
        samples.projects,
        selection: 2,
        onChanged: (i) => _show('Project  ·  ${samples.projects[i]}'),
      ),
    );
    list.expand();
    _caption(panel, 'ComboBox', 'NSComboBox', 'UITextField + UIMenu');
    _add(
      panel,
      ComboBox(
        samples.locations,
        placeholder: 'Choose a city or enter a new one',
        onChanged: (name) => _show('Location  ·  $name'),
      ),
    );
    final dates = _section(page, 'calendar', 'Schedule');
    dates.style
      ..gap = 14
      ..setPadding(.vertical, 16);
    _caption(dates, 'Calendar', 'NSDatePicker', 'UIDatePicker');
    final center = dates.container()..expand();
    center.style
      ..alignItems = .center
      ..justifyContent = .center;
    late NativeElement selected;
    final calendar = _add(
      center,
      Calendar(
        value: samples.date,
        onChanged: (d) {
          selected.text = _date(d);
          _show('Meeting date  ·  ${_date(d)}');
        },
      ),
    );
    selected = _styled(center.label(_date(calendar.value), fontSize: 18), .heading);
    _resetters.add(() => selected.text = _date(samples.date));
    _styled(dates.label('Select a day to update the meeting date.', fontSize: 13), .secondary);
  }

  void _caption(NativeElement panel, String name, String mac, String ios) {
    final caption = _styled(panel.label(name, fontSize: 12), .secondary);
    _names[caption] = [name, mac, ios];
  }

  void _contacts(NativeElement page) {
    final person = _section(page, 'person.text.rectangle', 'Personal details');
    final address = _section(page, 'mappin.and.ellipse', 'Location and address');
    for (final hint in AutofillHint.values) {
      final name = '${hint.name[0].toUpperCase()}${hint.name.substring(1)}';
      final label = name.replaceAllMapped(RegExp(r'[A-Z]'), (m) => ' ${m[0]}').trim();
      _add(
        _row(hint.index < 9 ? person : address, hint.name, 'NSTextField', 'UITextField'),
        AutofillField(
          hint,
          placeholder: label,
          onChanged: (s) => _show('$label  ·  ${s.runes.length} characters'),
        ),
        key: 'contact.${hint.name}',
        expand: true,
      );
    }
  }

  void _browser(NativeElement page, _Body? previous) {
    final panel = _section(page, 'square.stack.3d.up', 'Generated views');
    panel.style
      ..gap = 12
      ..setPadding(.vertical, 16);
    final detail = _section(page, 'chevron.left.forwardslash.chevron.right', 'Dart binding');
    detail.style
      ..gap = 12
      ..setPadding(.vertical, 20);
    final heading = _styled(detail.label('', fontSize: 19), .heading);
    final parents = _styled(detail.label('', fontSize: 13), .secondary);
    final package = detail.control(const SelectableText(''));
    final example = detail.container()..expand();
    example.style
      ..gap = 8
      ..justifyContent = .center;
    final note = _styled(detail.label('', fontSize: 12), .secondary);
    late ControlElement<int> kit;
    late ControlElement<String> search;
    NativeElement? list;
    void refresh() {
      list?.dispose();
      final mac = kit.value == 0;
      final views = mac ? appkitViews : uikitViews;
      final query = search.value.toLowerCase();
      final items = views.keys.where((v) => v.toLowerCase().contains(query)).toList();
      final prefix = mac ? 'ns' : 'ui';
      final backend = mac ? 'AppKit' : 'UIKit';
      final library = backend.toLowerCase();
      package.value = 'package:native_ui_${library}_sdk/$library.dart';
      void display(String name) {
        _selectedView = name;
        for (final child in example.children.toList()) {
          child.dispose();
        }
        heading.text = name.isEmpty ? 'No matching views' : name;
        parents.text = name.isEmpty ? 'Try another search.' : 'Extends ${views[name]}';
        note.text = '${items.length} of ${views.length} $backend views';
        if (name.isEmpty) return;
        _styled(example.label('For a detached $backend view', fontSize: 13), .secondary);
        for (final line in [
          'void attach(NativeElement root, $prefix.$name view) {',
          '  final kit = root.platform as $prefix.$backend;',
          '  root.mount(kit.view(view));',
          '}',
        ]) {
          example.control(SelectableText(line));
        }
        _styled(
          example.label('Import the SDK as $prefix. Check OS availability.', fontSize: 12),
          .secondary,
        );
        panel.relayout();
      }

      if (items.isEmpty) {
        list = panel.label('No results', fontSize: 13);
        display('');
      } else {
        final index = items.contains(_selectedView) ? items.indexOf(_selectedView) : 0;
        list = panel.control(
          ListBox(
            items,
            selection: index,
            onChanged: (i) {
              display(items[i]);
              _show('$backend  ·  ${items[i]}');
            },
          ),
        )..expand();
        display(items[index]);
      }
      panel.relayout();
    }

    _selectedView = previous?._selectedView ?? 'NSButton';
    kit = _add(
      panel,
      SegmentedControl(['AppKit', 'UIKit'], onChanged: (_) => refresh()),
      key: 'browser.kit',
    );
    search = _add(
      panel,
      SearchField(placeholder: 'Find a native class', onChanged: (_) => refresh()),
      key: 'browser.query',
    );
    _resetters.add(() {
      _selectedView = 'NSButton';
      refresh();
    });
    refresh();
  }
}

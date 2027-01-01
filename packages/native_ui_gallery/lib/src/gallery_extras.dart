part of 'gallery.dart';

extension _MoreControls on _Body {
  List<Widget> _actions() => [
    _rows('hand.tap', 'Button styles', [
      for (final (style, title, symbol) in [
        (ui.ButtonStyle.plain, 'Learn more', 'arrow.up.right'),
        (ui.ButtonStyle.bordered, 'Duplicate', 'doc.on.doc'),
        (ui.ButtonStyle.filled, 'Continue', 'arrow.right'),
        (ui.ButtonStyle.glass, 'Favorite', 'heart'),
      ])
        _row(
          'ActionButton · ${style.name}',
          'NSButton · ${style.name}',
          'UIButton · ${style.name}',
          NativeControl<String>(
            (_) => ui.ActionButton(
              title,
              style: style,
              symbol: symbol,
              onPressed: () => _show('Pressed  ·  $title'),
            ),
          ),
        ),
      _row(
        'IconButton',
        'NSButton',
        'UIButton',
        NativeControl<String>(
          (_) => ui.IconButton(
            'paperplane.fill',
            label: 'Send',
            onPressed: () => _show('Pressed  ·  Send'),
          ),
        ),
      ),
      _row(
        'ToggleButton',
        'NSButton',
        'UIButton',
        _bind(
          model.pinned,
          (v, change) => NativeControl<bool>(
            (emit) => ui.ToggleButton('Pin', value: v, onChanged: emit),
            restorationId: 'ToggleButton',
            onChanged: change,
          ),
          (v) => v ? 'Pinned' : 'Unpinned',
        ),
      ),
      _row(
        'MenuButton',
        'NSPopUpButton',
        'UIButton + UIMenu',
        _bind(
          model.share,
          (v, change) => NativeControl<int>(
            (emit) => ui.MenuButton('Share', samples.sharing, selection: v, onChanged: emit),
            restorationId: 'MenuButton',
            onChanged: change,
          ),
          (i) => 'Share  ·  ${samples.sharing[i]}',
        ),
      ),
    ]),
    _rows('dial.medium', 'Options and capacity', [
      _row(
        'RadioGroup',
        'NSStackView + NSButton',
        'UIStackView + UIButton',
        _bind(
          model.priority,
          (v, change) => RadioGroup(
            samples.priorities,
            selection: v,
            onChanged: change,
            restorationId: 'RadioGroup',
          ),
          (i) => 'Priority  ·  ${samples.priorities[i]}',
        ),
        flex: 2,
      ),
      _row(
        'DisclosureButton',
        'NSButton',
        'UIButton',
        _bind(
          model.details,
          (v, change) => NativeControl<bool>(
            (emit) => ui.DisclosureButton(expanded: v, onChanged: emit),
            restorationId: 'DisclosureButton',
            onChanged: change,
          ),
          (show) => show ? 'Use the slider to change the capacity meter.' : 'Collapsed',
        ),
        before: _readout(() => model.details.value ? 'Details visible' : 'Details hidden'),
      ),
      _row(
        'DiscreteSlider',
        'NSSlider',
        'UISlider',
        _bind(
          model.capacity,
          (v, change) => NativeControl<int>(
            (emit) => ui.DiscreteSlider(divisions: 10, value: v, onChanged: emit),
            restorationId: 'DiscreteSlider',
            onChanged: change,
          ),
          (i) => 'Capacity  ·  ${i * 10}%',
        ),
        expand: true,
      ),
      _row(
        'LevelIndicator',
        'NSLevelIndicator',
        'UIProgressView',
        Watch((_) {
          final level = model.capacity.value / 10;
          return NativeControl<double>((_) => ui.LevelIndicator(value: level));
        }),
        expand: true,
      ),
      _row('SelectableText', 'NSTextField', 'UITextView', _selectable('Select and copy me')),
    ]),
  ];

  List<Widget> _lists() => [
    _section('list.bullet', 'Projects', [
      _caption('ListBox', 'NSTableView', 'UITableView'),
      _bind(
        model.project,
        (v, change) =>
            ListBox(samples.projects, selection: v, onChanged: change, restorationId: 'ListBox'),
        (i) => 'Project  ·  ${samples.projects[i]}',
      ).onMount(_expand),
      _caption('ComboBox', 'NSComboBox', 'UITextField + UIMenu'),
      _bind(
        model.field('ComboBox'),
        (v, change) => NativeControl<String>(
          (emit) => ui.ComboBox(
            samples.locations,
            value: v,
            placeholder: 'Choose a city or enter a new one',
            onChanged: emit,
          ),
          restorationId: 'ComboBox',
          onChanged: change,
        ),
        (s) => 'Location  ·  $s',
      ),
    ], gap: 14),
    _section('calendar', 'Schedule', [
      _caption('Calendar', 'NSDatePicker', 'UIDatePicker'),
      Column(
        flex: 1,
        crossAxisAlignment: .center,
        mainAxisAlignment: .center,
        children: [
          _dateInput(
            'Calendar',
            model.meeting,
            ui.Calendar.new,
            (d) => 'Meeting date  ·  ${_date(d)}',
          ),
          _styled(SignalText(() => _date(model.meeting.value), fontSize: 18), .heading),
        ],
      ),
      _hint('Select a day to update the meeting date.', 13),
    ], gap: 14),
  ];

  List<Widget> _contacts() {
    Widget contact(ui.AutofillHint hint) {
      final name = '${hint.name[0].toUpperCase()}${hint.name.substring(1)}';
      final label = name.replaceAllMapped(RegExp(r'[A-Z]'), (m) => ' ${m[0]}').trim();
      return _field(
        hint.name,
        label,
        ({required value, required placeholder, required onChanged}) =>
            ui.AutofillField(hint, value: value, placeholder: placeholder, onChanged: onChanged),
        label,
        count: true,
        id: 'contact.${hint.name}',
      );
    }

    return [
      _rows(
        'person.text.rectangle',
        'Personal details',
        ui.AutofillHint.values.take(9).map(contact).toList(),
      ),
      _rows(
        'mappin.and.ellipse',
        'Location and address',
        ui.AutofillHint.values.skip(9).map(contact).toList(),
      ),
    ];
  }

  Widget _selectable(String text) => NativeControl<String>((_) => ui.SelectableText(text));

  List<Widget> _browser() {
    final matches = computed(() {
      final mac = model.kit.value == 0;
      final views = mac ? appkitViews : uikitViews;
      final query = model.query.value.toLowerCase();
      final items = views.keys.where((v) => v.toLowerCase().contains(query)).toList();
      return (
        items: items,
        views: views,
        backend: mac ? 'AppKit' : 'UIKit',
        prefix: mac ? 'ns' : 'ui',
      );
    });
    final selected = computed(() {
      final items = matches.value.items;
      final name = model.selectedView.value;
      return items.contains(name) ? name : items.firstOrNull ?? '';
    });
    return [
      _section('square.stack.3d.up', 'Generated views', [
        _bind(
          model.kit,
          (v, change) => SegmentedControl(
            const ['AppKit', 'UIKit'],
            selection: v,
            restorationId: 'browser.kit',
            onChanged: change,
          ),
          (i) => i == 0 ? 'AppKit views' : 'UIKit views',
        ),
        _bind(
          model.query,
          (v, change) => SearchField(
            value: v,
            placeholder: 'Find a native class',
            restorationId: 'browser.query',
            onChanged: change,
          ),
          (s) => s.isEmpty ? 'Search cleared' : 'Search  ·  $s',
        ),
        Watch((_) {
          final data = matches.value;
          if (data.items.isEmpty) return const Text('No results', fontSize: 13);
          return ListBox(
            data.items,
            selection: data.items.indexOf(selected.value),
            onChanged: (i) {
              model.selectedView.value = data.items[i];
              _show('${data.backend}  ·  ${data.items[i]}');
            },
          ).onMount(_expand);
        }),
      ], gap: 12),
      _section(
        'chevron.left.forwardslash.chevron.right',
        'Dart binding',
        [
          _styled(
            SignalText(
              () => selected.value.isEmpty ? 'No matching views' : selected.value,
              fontSize: 19,
            ),
            .heading,
          ),
          _styled(
            SignalText(
              () => selected.value.isEmpty
                  ? 'Try another search.'
                  : 'Extends ${matches.value.views[selected.value]}',
              fontSize: 13,
            ),
            .secondary,
          ),
          Watch((_) {
            final library = matches.value.backend.toLowerCase();
            return _selectable('package:native_ui_${library}_sdk/$library.dart');
          }),
          Watch((_) {
            final name = selected.value;
            final prefix = matches.value.prefix, backend = matches.value.backend;
            return Column(
              flex: 1,
              gap: 8,
              mainAxisAlignment: .center,
              children: [
                if (name.isNotEmpty) ...[
                  _hint('For a detached $backend view', 13),
                  for (final line in [
                    'void attach(NativeElement root, $prefix.$name view) {',
                    '  final kit = root.platform as $prefix.$backend;',
                    '  root.mount(kit.view(view));',
                    '}',
                  ])
                    _selectable(line),
                  _hint('Import the SDK as $prefix. Check OS availability.'),
                ],
              ],
            );
          }),
          _styled(
            SignalText(() {
              final data = matches.value;
              return '${data.items.length} of ${data.views.length} ${data.backend} views';
            }, fontSize: 12),
            .secondary,
          ),
        ],
        gap: 12,
        vertical: 20,
      ),
    ];
  }
}

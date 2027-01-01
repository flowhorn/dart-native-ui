import 'package:native_ui_core/tree.dart' as ui;
import 'package:native_ui_signals/native_ui_signals.dart';

import 'gallery_style.dart';
import 'gallery_samples.dart' as samples;
import 'gallery_index.g.dart';

part 'gallery_extras.dart';

const _web = bool.fromEnvironment('dart.library.js_interop');
const _subtitles = [
  'Selection, values and feedback',
  'Contact, formats and notes',
  'Sidebar, page stack and tabs',
  'Buttons, menus and indicators',
  'Tables, suggestions and calendars',
  'Native contact and address hints',
  'AppKit and UIKit view bindings',
];

/// The host keeps this model across reassembly. Mounted widgets own their
/// subscriptions, so replacing a host never keeps its views in the model.
class _Model {
  final page = signal(0);
  final names = signal(0);
  final message = signal('Drag the slider or choose a symbol to try a callback.');
  final _defaults = <void Function()>[];
  final _fields = <String, Signal<String>>{};

  Signal<T> _input<T>(T initial) {
    final value = signal(initial);
    _defaults.add(() => value.value = initial);
    return value;
  }

  Signal<String> field(String id) => _fields.putIfAbsent(id, () => _input(''));
  late final period = _input(1);
  late final dots = _input(1);
  late final symbol = _input(0);
  late final color = _input(0x7464ed);
  late final date = _input(samples.date);
  late final time = _input(samples.date);
  late final running = _input(true);
  late final checked = _input(false);
  late final count = _input(3.0);
  late final rating = _input(4);
  late final progress = _input(.65);
  late final appointment = _input(samples.date);
  late final notes = _input(samples.notes);
  late final tab = _input(0);
  late final pinned = _input(false);
  late final share = _input(0);
  late final priority = _input(1);
  late final details = _input(false);
  late final capacity = _input(6);
  late final project = _input(2);
  late final meeting = _input(samples.date);
  late final kit = _input(0);
  late final query = _input('');
  late final selectedView = _input('NSButton');
  int depth = 1;

  void show(String text) => message.value = text.replaceAll('\n', ' ');

  void reset() => batch(() {
    for (final reset in _defaults) {
      reset();
    }
    show('All controls and fields reset');
  });
}

class Gallery {
  Gallery({this.decorateView, this.markStatus});
  final void Function(ui.NativeView, GalleryStyle)? decorateView;
  final void Function(ui.NativeView)? markStatus;
  final _model = _Model();
  bool _built = false;
  late final sidebar = ui.Sidebar(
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
    onChanged: _switchPage,
  );

  void build(NativeElement root) {
    _Body(this).mount(root);
    if (_built) _model.show('Hot reloaded  ·  ${sidebar.items[_model.page.value]}');
    _built = true;
  }

  void _switchPage(int index) {
    _model.page.value = index;
    _model.show(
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
}

void _expand(NativeElement element) {
  element.style
    ..flexBasis = 0
    ..flexGrow = 1
    ..flexShrink = 1;
}

Widget _symbol(String name, [double? size]) =>
    NativeControl<String>((_) => ui.SymbolImage(name)).onMount((e) {
      if (size != null) {
        e.style
          ..width = size
          ..height = size;
      }
    });

/// The only native references are for host-specific decoration, responsive
/// layout and the native navigation stack. Data flows through the model.
class _Body {
  _Body(this.gallery);
  final Gallery gallery;
  _Model get model => gallery._model;
  void _show(String text) => model.show(text);
  late final NativeElement _header, _heading, _naming;
  late final ui.NavigationStack _stack;
  final _rowLabels = <NativeElement>[];
  final _pages = <NativeElement>[];
  late final bool _dom;

  Widget _styled(Widget child, GalleryStyle role) => child.onMount((element) {
    final backend = element.platform;
    if (backend is GalleryStyling) {
      backend.decorateGalleryView(element.view, role);
    } else {
      gallery.decorateView?.call(element.view, role);
    }
  });

  Widget _hint(String text, [double size = 12]) => _styled(Text(text, fontSize: size), .secondary);
  Widget _readout(String Function() read) => _styled(SignalText(read), .number);

  Widget _bind<T>(
    Signal<T> state,
    Widget Function(T, ValueChanged<T>) render,
    String Function(T) describe,
  ) {
    void change(T value) {
      state.value = value;
      _show(describe(value));
    }

    return Watch((_) => render(state.value, change));
  }

  void _layout(ui.LayoutContext context, LayoutConstraints constraints) {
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

  void mount(NativeElement root) {
    _dom = _web && root.platform is! GalleryStyling;
    root.layoutBuilder(_layout);
    root.style
      ..setPadding(.horizontal, 26)
      ..setPadding(.vertical, 22)
      ..gap = 18;
    _topBar().mount(root);
    for (final sections in [
      [_selection(), _feedback()],
      [_identity(), _formats()],
      [_stackDemo(), _tabDemo()],
      _actions(),
      _lists(),
      _contacts(),
      _browser(),
    ]) {
      Row(gap: 20, flex: 1, crossAxisAlignment: .stretch, children: sections)
          .onMount((page) {
            _pages.add(page);
            page.style.flexShrink = 1;
          })
          .mount(root);
    }
    _footer().mount(root);
    root.onDispose(
      effect(() {
        final index = model.page.value;
        for (final (i, page) in _pages.indexed) {
          page.style.display = i == index ? .flex : .none;
        }
        untracked(root.relayout);
      }),
    );
  }

  Widget _topBar() => Row(
    gap: 12,
    children: [
      _styled(
        Container(
          width: 44,
          height: 44,
          crossAxisAlignment: .center,
          mainAxisAlignment: .center,
          child: _symbol('square.grid.2x2.fill'),
        ),
        .accentBackground,
      ),
      Column(
        flex: 1,
        children: [
          _styled(
            SignalText(() => gallery.sidebar.items[model.page.value], fontSize: 23),
            .heading,
          ),
          _styled(SignalText(() => _subtitles[model.page.value], fontSize: 13), .secondary),
        ],
      ).onMount((e) {
        _heading = e;
        e.style.flexShrink = 1;
      }),
      Row(
        gap: 8,
        flex: 1,
        mainAxisAlignment: .flexEnd,
        children: [
          _hint('Names'),
          _bind(
            model.names,
            (v, change) => SegmentedControl(
              ['Dart', 'AppKit', 'UIKit', if (_dom) 'DOM'],
              restorationId: 'names',
              selection: v,
              onChanged: change,
            ),
            (i) => [
              'Shared Dart names',
              'AppKit class names',
              'UIKit class names',
              'Browser DOM elements',
            ][i],
          ),
        ],
      ).onMount((e) {
        _naming = e;
        e.style.flexShrink = 1;
      }),
    ],
  ).onMount((e) => _header = e);

  Widget _footer() => Row(
    gap: 10,
    children: [
      Container(
        glassRadius: 19,
        height: 38,
        direction: .row,
        crossAxisAlignment: .center,
        gap: 9,
        flex: 1,
        children: [
          _symbol('waveform.path.ecg', 18),
          _styled(SignalText(() => model.message.value, fontSize: 13), .secondary).onMount((e) {
            _expand(e);
            if (_dom) gallery.markStatus?.call(e.view);
          }),
        ],
      ).onMount(
        (e) => e.style
          ..flexShrink = 1
          ..setPadding(.horizontal, 14),
      ),
      _styled(
        Button(
          'Reset all',
          onPressed: () {
            _stack.popToRoot();
            model.reset();
          },
        ),
        .glass,
      ),
    ],
  );

  Widget _name(String name, String mac, String ios, double size) => SignalText(
    () => switch (model.names.value) {
      1 => mac,
      2 => ios,
      3 => _domName(name),
      _ => name,
    },
    fontSize: size,
  );
  Widget _caption(String name, String mac, String ios) =>
      _styled(_name(name, mac, ios, 12), .secondary);

  Widget _section(
    String icon,
    String name,
    List<Widget> children, {
    double gap = 0,
    double vertical = 16,
  }) => _Section(
    icon: icon,
    title: _styled(Text(name, fontSize: 15), .heading),
    panel: _styled(Column(gap: gap, children: children), .panel).onMount(
      (e) => e.style
        ..flexGrow = 1
        ..setPadding(.horizontal, _web ? 18 : 16)
        ..setPadding(.vertical, vertical),
    ),
  );

  Widget _rows(String icon, String name, List<Widget> rows) => _section(icon, name, [
    for (final (i, row) in rows.indexed) ...[
      if (i > 0) _styled(const SizedBox(height: 1), .separator),
      row,
    ],
  ], vertical: 4);

  Widget _row(
    String name,
    String mac,
    String ios,
    Widget control, {
    Widget? before,
    Widget? after,
    bool expand = false,
    double flex = 1,
  }) => Row(
    gap: 8,
    flex: flex,
    mainAxisAlignment: .flexEnd,
    children: [
      _name(name, mac, ios, 13).onMount((e) {
        _rowLabels.add(e);
        if (_web || e.platform is GalleryStyling) {
          e.style.flexShrink = 1;
          if (expand) e.style.maxWidthPercent = 46;
        }
        e.style
          ..minWidth = 150
          ..flexGrow = expand ? 0 : 1;
      }),
      ?before,
      if (expand) control.onMount(_expand) else control,
      ?after,
    ],
  ).onMount((e) => e.style.flexShrink = 1);

  Widget _stackDemo() => _section('square.stack.3d.up', 'Navigation stack', [
    _caption('NavigationBar', 'NSStackView + NSButton', 'UINavigationBar'),
    const Container(flex: 1).onMount(_mountStack),
    _hint('Back restores the previous page.'),
  ], gap: 16);

  void _mountStack(NativeElement host) {
    final depth = model.depth;
    var restoring = true;
    _stack = ui.NavigationStack(
      host,
      onChanged: (title, level) {
        if (restoring) return;
        model.depth = level;
        _show('Page $level  ·  $title');
      },
    );
    void push(
      String name,
      String icon,
      String title,
      int level,
      String action,
      void Function() next,
    ) {
      _stack.push(name, (body) {
        _destination(icon, title, 'Page $level of 3', Button(action, onPressed: next)).mount(body);
      });
    }

    void note() =>
        push('Field notes', 'doc.text.fill', 'Field notes', 3, 'Back to library', _stack.popToRoot);
    void folder() => push('Research', 'folder.fill', 'Research', 2, 'Open field notes', note);
    push('Library', 'books.vertical.fill', 'Project library', 1, 'Open research folder', folder);
    if (depth >= 2) folder();
    if (depth >= 3) note();
    restoring = false;
  }

  Widget _destination(String icon, String title, String detail, Widget action) => Column(
    flex: 1,
    gap: 12,
    crossAxisAlignment: .center,
    mainAxisAlignment: .center,
    children: [
      _symbol(icon, 56),
      _styled(Text(title, fontSize: 20), .heading),
      _hint(detail, 13),
      action,
    ],
  );

  Widget _tabDemo() => _section('rectangle.3.group', 'Tabs', [
    _caption('TabBar', 'NSSegmentedControl', 'UITabBar'),
    _bind(
      model.tab,
      (v, change) => TabBar(
        [for (final item in samples.destinations) item.name],
        selection: v,
        onChanged: change,
        restorationId: 'TabBar',
      ),
      (i) => 'Selected tab  ·  ${samples.destinations[i].name}',
    ),
    for (final (i, item) in samples.destinations.indexed)
      _destination(
        item.icon,
        item.name,
        item.detail,
        _bind(
          model.field('note.${item.name}'),
          (v, change) => TextField(
            value: v,
            restorationId: 'note.${item.name}',
            placeholder: 'Note for ${item.name}',
            onChanged: change,
          ),
          (s) => '${item.name}  ·  ${s.runes.length} characters',
        ).onMount((e) => e.style.width = 230),
      ).onMount((e) {
        e.onDispose(
          effect(() {
            e.style.display = model.tab.value == i ? .flex : .none;
            untracked(e.relayout);
          }),
        );
      }),
    _hint('Each tab keeps its own note.'),
  ], gap: 16);

  Widget _selection() => _rows('checklist', 'Selection', [
    _row(
      'SegmentedControl',
      'NSSegmentedControl',
      'UISegmentedControl',
      _bind(
        model.period,
        (v, change) => SegmentedControl(
          samples.periods,
          selection: v,
          onChanged: change,
          restorationId: 'SegmentedControl',
        ),
        (i) => 'Period  ·  ${samples.periods[i]}',
      ),
      expand: true,
    ),
    _row(
      'PageControl',
      'NSSegmentedControl',
      'UIPageControl',
      _bind(
        model.dots,
        (v, change) => NativeControl<int>(
          (emit) => ui.PageControl(pages: 5, selection: v, onChanged: emit),
          onChanged: change,
          restorationId: 'PageControl',
        ),
        (i) => 'Page ${i + 1} of 5',
      ),
      expand: true,
    ),
    _row(
      'Picker',
      'NSPopUpButton',
      'UIButton + UIMenu',
      _bind(
        model.symbol,
        (v, change) => Picker(
          samples.symbols.keys.toList(),
          selection: v,
          onChanged: change,
          restorationId: 'Picker',
        ),
        (i) => 'Symbol  ·  ${samples.symbols.keys.elementAt(i)}',
      ),
      expand: true,
    ),
    _row(
      'SymbolImage',
      'NSImageView',
      'UIImageView',
      Watch((_) => _symbol(samples.symbols.values.elementAt(model.symbol.value))),
      before: _hint('From picker'),
    ),
    _row(
      'ColorWell',
      'NSColorWell',
      'UIColorWell',
      _bind(
        model.color,
        (v, change) => ColorWell(value: v, onChanged: change, restorationId: 'ColorWell'),
        (rgb) => 'Color  ·  #${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}',
      ),
    ),
    _row(
      'DatePicker',
      'NSDatePicker',
      'UIDatePicker',
      _dateInput('DatePicker', model.date, ui.DatePicker.new, (d) => 'Date  ·  ${_date(d)}'),
    ),
    _row(
      'TimePicker',
      'NSDatePicker',
      'UIDatePicker',
      _dateInput('TimePicker', model.time, ui.TimePicker.new, (d) => 'Time  ·  ${_time(d)}'),
    ),
  ]);

  String _date(DateTime d) => d.toIso8601String().substring(0, 10);
  String _time(DateTime d) => d.toIso8601String().substring(11, 16);

  Widget _dateInput(
    String id,
    Signal<DateTime> state,
    ui.TemporalControl Function({
      required DateTime value,
      required ValueChanged<DateTime> onChanged,
    })
    make,
    String Function(DateTime) describe,
  ) => _bind(
    state,
    (v, change) => NativeControl<DateTime>(
      (emit) => make(value: v, onChanged: emit),
      onChanged: change,
      restorationId: id,
    ),
    describe,
  );

  Widget _feedback() => _rows('slider.horizontal.3', 'Values and feedback', [
    _row(
      'Toggle',
      'NSSwitch',
      'UISwitch',
      _bind(
        model.running,
        (v, change) => Toggle(value: v, onChanged: change, restorationId: 'Toggle'),
        (on) => on ? 'Activity started' : 'Activity stopped',
      ),
      before: _hint('Run spinner'),
    ),
    _row(
      'ActivityIndicator',
      'NSProgressIndicator',
      'UIActivityIndicatorView',
      Watch((_) => ActivityIndicator(running: model.running.value)),
    ),
    _row(
      'Checkbox',
      'NSButton',
      'UIButton',
      _bind(
        model.checked,
        (v, change) => Checkbox(value: v, onChanged: change, restorationId: 'Checkbox'),
        (on) => on ? 'Checkbox selected' : 'Checkbox cleared',
      ),
      before: _readout(() => model.checked.value ? 'Checked' : 'Unchecked'),
    ),
    _row(
      'Stepper',
      'NSStepper',
      'UIStepper',
      _bind(
        model.count,
        (v, change) => Stepper(value: v, max: 20, onChanged: change, restorationId: 'Stepper'),
        (n) => 'Stepper  ·  ${n.toInt()} of 20',
      ),
      before: _readout(() => model.count.value.toInt().toString()),
    ),
    _row(
      'Rating',
      'NSLevelIndicator',
      'UISegmentedControl',
      _bind(
        model.rating,
        (v, change) => Rating(value: v, onChanged: change, restorationId: 'Rating'),
        (n) => 'Rating  ·  $n of 5',
      ),
    ),
    _row(
      'Slider',
      'NSSlider',
      'UISlider',
      _bind(
        model.progress,
        (v, change) => Slider(value: v, onChanged: change, restorationId: 'Slider'),
        (v) => 'Progress  ·  ${(100 * v).round()}%',
      ),
      expand: true,
      after: _readout(() => '${(100 * model.progress.value).round()}%')
          .onMount((e) => e.style.width = 42),
    ),
    _row(
      'ProgressBar',
      'NSProgressIndicator',
      'UIProgressView',
      SignalProgressBar(model.progress),
      expand: true,
    ),
  ]);

  Widget _field(
    String name,
    String placeholder,
    ui.Field Function({
      required String value,
      required String placeholder,
      required ValueChanged<String> onChanged,
    })
    make,
    String label, {
    bool count = false,
    String? id,
  }) {
    final key = id ?? name;
    return _row(
      name,
      name == 'SecureField' ? 'NSSecureTextField' : 'NSTextField',
      'UITextField',
      _bind(
        model.field(key),
        (v, change) => NativeControl<String>(
          (emit) => make(value: v, placeholder: placeholder, onChanged: emit),
          restorationId: key,
          onChanged: change,
        ),
        (s) => count ? '$label  ·  ${s.runes.length} characters' : '$label  ·  $s',
      ),
      expand: true,
    );
  }

  Widget _identity() => _rows('person.crop.circle', 'Contact and account', [
    _field('TextField', 'Full name', ui.TextField.new, 'Name'),
    _field('UsernameField', 'Username', ui.UsernameField.new, 'Username'),
    _field('EmailField', 'you@example.com', ui.EmailField.new, 'Email'),
    _field('PhoneField', '+1 555 0100', ui.PhoneField.new, 'Phone'),
    _field('UrlField', 'https://example.com', ui.UrlField.new, 'URL'),
    _field('SecureField', 'Password', ui.SecureField.new, 'Password', count: true),
    _field(
      'OneTimeCodeField',
      'Verification code',
      ui.OneTimeCodeField.new,
      'Verification code',
      count: true,
    ),
  ]);

  Widget _formats() => _rows('text.cursor', 'Formats and notes', [
    _row(
      'SearchField',
      'NSSearchField',
      'UISearchBar',
      _bind(
        model.field('SearchField'),
        (v, change) => SearchField(
          value: v,
          placeholder: 'Find a symbol',
          restorationId: 'SearchField',
          onChanged: change,
        ),
        (text) {
          if (text.isEmpty) return 'Search cleared';
          final hits = samples.symbols.keys.where(
            (s) => s.toLowerCase().contains(text.toLowerCase()),
          );
          return hits.isEmpty ? 'No matching symbols' : hits.join('  ·  ');
        },
      ),
      expand: true,
    ),
    _field('PostalCodeField', 'Postal code', ui.PostalCodeField.new, 'Postal code'),
    _field('IntegerField', 'Whole number', ui.IntegerField.new, 'Integer'),
    _field('DecimalField', '0.00', ui.DecimalField.new, 'Decimal'),
    _row(
      'DateTimePicker',
      'NSDatePicker',
      'UIDatePicker',
      _dateInput(
        'DateTimePicker',
        model.appointment,
        ui.DateTimePicker.new,
        (d) => 'Date and time  ·  ${_date(d)}   ${_time(d)}',
      ).onMount((e) {
        if (_web || e.platform is GalleryStyling) e.style.flexShrink = 1;
      }),
    ),
    _row(
      'TextArea',
      'NSTextView',
      'UITextView',
      _bind(
        model.notes,
        (v, change) => TextArea(value: v, onChanged: change, restorationId: 'TextArea'),
        (s) => 'Notes  ·  ${s.runes.length} characters',
      ),
      flex: 2,
      expand: true,
    ),
  ]);
}

class _Section extends Component {
  const _Section({required this.icon, required this.title, required this.panel});
  final String icon;
  final Widget title, panel;

  @override
  Widget build(BuildContext context) => Column(
    flex: 1,
    gap: 10,
    children: [
      Row(gap: 7, children: [_symbol(icon, 18), title]),
      panel,
    ],
  ).onMount((e) => e.style.flexShrink = 1);
}

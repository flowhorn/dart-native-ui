import 'package:native_ui_components/native_ui_components.dart';
import 'package:native_ui_yoga/native_ui_yoga.dart' as ui;
import 'package:test/test.dart';

class _View implements ui.NativeView {
  _View([this.text = '', this.press]);
  final void Function()? press;
  @override
  String text;
  @override
  ui.ViewSize get intrinsicSize => (width: text.length * 8.0, height: 24);
  @override
  late ui.ViewFrame frame;
  @override
  void add(ui.NativeView child) {}
  @override
  void activate() => press!();
  @override
  void dispose() {}
}

class _Control<T> extends _View implements ui.ControlView<T> {
  _Control(this.spec) : value = spec.initial;
  final ui.Control<T> spec;
  @override
  T value;

  void edit(T next) {
    value = next;
    spec.onChanged?.call(next);
  }
}

class _Platform implements ui.ControlPlatform {
  @override
  ui.NativeView container() => _View();
  @override
  ui.NativeView label(String text, {double fontSize = 14}) => _View(text);
  @override
  ui.NativeView button(String title, {required void Function() onPressed}) =>
      _View(title, onPressed);
  @override
  ui.ControlView<T> control<T>(ui.Control<T> spec) => _Control(spec);
}

class _Panel extends StatefulComponent {
  const _Panel(this.builder, {super.key});
  final Widget Function(_PanelState) builder;
  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  int count = 0, builds = 0, updates = 0, disposals = 0;
  void increment() => setState(() => count++);
  @override
  void didUpdateWidget(_Panel oldWidget) => updates++;
  @override
  void dispose() => disposals++;
  @override
  Widget build(BuildContext context) {
    builds++;
    return widget.builder(this);
  }
}

void main() {
  setUpAll(ui.Yoga.initialize);
  late NativeElement root;
  setUp(() {
    root = NativeElement.root(platform: _Platform(), engine: const ui.YogaLayoutEngine());
    addTearDown(root.dispose);
  });

  test('setState patches leaves and replaces callbacks without a component view', () {
    late _PanelState state;
    final calls = <int>[];
    _Panel((s) {
      state = s;
      final version = s.count;
      return Column(
        children: [
          Text('Count $version'),
          Button('Add', onPressed: s.increment),
          Slider(value: version / 10, onChanged: (_) => calls.add(version)),
          Builder(
            builder: (context) {
              expect(context.findAncestorStateOfType<_PanelState>(), same(s));
              expect(context.findAncestorWidgetOfExactType<_Panel>(), same(s.widget));
              return const Text('Ready');
            },
          ),
        ],
      );
    }).mount(root);
    final nodes = root.children.single.children.toList();
    nodes[1].view.activate();
    expect(state.count, 1);
    expect(root.children.single.children, orderedEquals(nodes));
    expect((nodes.first.view as _View).text, 'Count 1');
    final slider = nodes[2].view as _Control<double>;
    expect(slider.value, 0.1);
    expect(calls, isEmpty);
    slider.edit(0.7);
    expect(calls, [1]);
    root.dispose();
    expect(state.disposals, 1);
    expect(state.mounted, isFalse);
    expect(state.increment, throwsStateError);
  });

  test('keys move state and native views, removals dispose them exactly once', () {
    late _PanelState list;
    final states = <String, _PanelState>{};
    _Panel((s) {
      list = s;
      final names = switch (s.count) {
        0 => ['A', 'B'],
        1 => ['B', 'C', 'A'],
        _ => ['B'],
      };
      return Column(
        children: [
          for (final name in names)
            _Panel(key: name, (entry) {
              states[name] = entry;
              return Text('$name ${entry.count}');
            }),
        ],
      );
    }).mount(root);
    root.layout(width: 300, height: 300);
    final first = root.children.single.children.first;
    final a = states['A']!..increment();
    expect(list.builds, 1);
    list.increment();
    expect(states['A'], same(a));
    expect(a.updates, 1);
    expect(root.children.single.children.last, same(first));
    expect(first.frame.top, 48);
    expect((first.view as _View).text, 'A 1');
    list.increment();
    expect(a.disposals, 1);
    expect(first.isDisposed, isTrue);
    expect(states['C']!.disposals, 1);
    expect(states['B']!.mounted, isTrue);
    root.dispose();
    expect(a.disposals, 1);
    expect(states['B']!.disposals, 1);
  });

  test('native construction options replace only the affected control', () {
    late _PanelState state;
    _Panel((s) {
      state = s;
      return Column(
        children: [
          Picker(['A', if (s.count == 2) 'B'], restorationId: 'picker'),
          const TextField(restorationId: 'input'),
        ],
      );
    }).mount(root);
    final picker = root.keyedControls['picker']!;
    final input = root.keyedControls['input']!..value = 'Edited';
    state.increment();
    expect(root.keyedControls['picker'], same(picker));
    state.increment();
    expect(picker.isDisposed, isTrue);
    expect(root.children.single.children.first, same(root.keyedControls['picker']));
    expect(input.value, 'Edited');
    final next = root.rebuilt(const TextField(restorationId: 'input').mount);
    addTearDown(next.dispose);
    expect(next.keyedControls['input']!.value, 'Edited');
  });

  test('onMount follows replacements through transparent components only once', () {
    final mounted = <NativeElement>[];
    late _PanelState state;
    _Panel((s) {
      state = s;
      return Picker(['A', if (s.count == 2) 'B']);
    }, key: 'choice').onMount(mounted.add).mount(root);
    final first = root.children.single;
    expect(mounted, [first]);
    state.increment();
    expect(mounted, [first]);
    state.increment();
    expect(first.isDisposed, isTrue);
    expect(mounted, [first, root.children.single]);
  });

  test('LayoutBuilder retains a field across local breakpoints', () {
    LayoutBuilder(
      height: 110,
      builder: (context, bounds) {
        return Container(
          direction: bounds.maxWidth < 400 ? .column : .row,
          children: const [
            Text('Name'),
            TextField(restorationId: 'name'),
          ],
        );
      },
    ).mount(root);
    root.layout(width: 300, height: 200);
    final field = root.keyedControls['name']!..value = 'Ada';
    expect(field.frame.top, 24);
    root.layout(width: 500, height: 200);
    expect(root.keyedControls['name'], same(field));
    expect(field.value, 'Ada');
    expect(field.frame.left, 32);
  });

  test('mounted trees can update and unmount independently', () {
    final first = const Text('A').mount(root);
    final second = const TextField(restorationId: 'draft').mount(root);
    final field = root.keyedControls['draft']!..value = 'Edited';
    second.update(const TextField(restorationId: 'draft'));
    expect(root.children.last, same(field));
    first.dispose();
    second.update(const Padding(padding: 8, child: Text('Done')));
    expect(field.isDisposed, isTrue);
    expect(root.children, hasLength(1));
    expect((root.children.single.children.single.view as _View).text, 'Done');
    second.dispose();
    second.dispose();
    expect(second.mounted, isFalse);
    expect(() => second.update(const Text('Oops')), throwsStateError);
    expect(root.children, isEmpty);
  });

  test('a failed first mount releases earlier leaves, bindings and restoration IDs', () {
    var cancelled = 0;
    late _PanelState state;
    final page = Column(
      children: [
        _Panel((s) {
          state = s;
          return const TextField(restorationId: 'draft');
        }),
        BoundText((emit) {
          emit('hello');
          return () => cancelled++;
        }),
        Builder(builder: (_) => throw StateError('failed')),
      ],
    );
    expect(() => page.mount(root), throwsStateError);
    expect(root.children, isEmpty);
    expect(root.keyedControls, isEmpty);
    expect(state.disposals, 1);
    expect(cancelled, 1);
    expect(
      () => BoundText(
        (_) =>
            () => cancelled++,
      ).mount(root),
      throwsStateError,
    );
    expect(cancelled, 2);
    expect(root.children, isEmpty);
  });

  test('rebinding a const control restores its input without replacing the view', () {
    late ValueChanged<bool> change;
    var cancelled = 0;
    Widget toggle() => BoundControl<bool>((emit) {
      change = emit;
      emit(false);
      return () => cancelled++;
    }, (value) => const Toggle());

    final tree = toggle().mount(root);
    final control = root.children.single.view as _Control<bool>;
    change(true);
    expect(control.value, true);
    tree.update(toggle());
    expect(root.children.single.view, same(control));
    expect(control.value, false);
    expect(cancelled, 1);
    tree.dispose();
    expect(cancelled, 2);
  });

  test('failed construction and duplicate sibling keys release subscriptions', () {
    late _PanelState state;
    expect(
      () => _Panel((s) {
        state = s;
        return const Column(children: [Text('a', key: 1), Text('b', key: 1)]);
      }).mount(root),
      throwsStateError,
    );
    expect(root.children, isEmpty);
    expect(state.disposals, 1);
  });
}

import 'package:native_ui/native_ui.dart';
import 'package:test/test.dart';

final class _Control implements NativeView {
  _Control(this.text, [this.action]);
  final void Function()? action;
  @override
  String text;
  @override
  ViewSize get intrinsicSize => (width: text.length * 10.0, height: 20);
  @override
  late ViewFrame frame;
  @override
  void activate() => action!();
  final subviews = <NativeView>[];
  @override
  void add(NativeView child) => subviews.add(child);
  int releases = 0;
  @override
  void dispose() => releases++;
}

final class _Value<T> extends _Control implements ControlView<T> {
  _Value(this.value) : super('');
  @override
  T value;
}

class _Backend implements ControlPlatform {
  @override
  ControlView<T> control<T>(Control<T> spec) => _Value<T>(spec.initial);

  @override
  NativeView container() => _Control('');
  @override
  NativeView label(String text, {double fontSize = 14}) => _Control(text);
  @override
  NativeView button(String title, {required void Function() onPressed}) =>
      _Control(title, onPressed);
}

void main() {
  setUpAll(Yoga.initialize);
  late NativeElement root;
  setUp(() => root = NativeElement.root(platform: _Backend()));
  tearDown(() => root.dispose());

  test('resize and text changes reposition native views relative to their parent', () {
    root.style.setPadding(.all, 10);
    final row = root.container();
    row.style
      ..flexDirection = .row
      ..gap = 8;
    final label = row.label('Hi');
    final button = row.button('Press', onPressed: () => label.text = 'Hello');
    button.style.flexGrow = 1;
    root.layout(width: 200, height: 80);
    expect(row.frame.left, 10);
    expect((button.view as _Control).frame, (left: 28.0, top: 0.0, width: 152.0, height: 20.0));
    button.view.activate();
    expect((button.view as _Control).frame.left, 58);
    root.layout(width: 300, height: 80);
    expect(button.frame.width, 222);
    expect((row.view as _Control).subviews, [label.view, button.view]);
  });

  test('disposal detaches a subtree, releases once and blocks further use', () {
    final row = root.container();
    final label = row.label('Text');
    expect(() => label.container(), throwsStateError);
    expect(() => label.layout(width: 1, height: 1), throwsStateError);
    row.dispose();
    expect(root.children, isEmpty);
    expect(root.style.children, isEmpty);
    expect(label.style.isDisposed, isTrue);
    expect(() => label.text = 'old', throwsStateError);
    row.dispose();
    root.dispose();
    expect((label.view as _Control).releases, 1);
  });

  test('rejects invalid host dimensions before crossing FFI', () {
    expect(() => root.layout(width: double.nan, height: 10), throwsArgumentError);
    expect(() => root.layout(width: 10, height: -1), throwsArgumentError);
  });

  test('rebuild restores compatible keyed edits across structural changes', () {
    root.control(const TextField(), key: 'name').value = 'Ada';
    root.control(const TextField(), key: 'default');
    root.control(const SecureField(), key: 'secret').value = 'hidden';
    root.control(Slider(max: 10), key: 'range').value = 8;
    root.layout(width: 240, height: 100);
    final next = root.rebuilt((root) {
      root.control(Slider(), key: 'range');
      root.control(const TextField(), key: 'secret');
      root.control(const TextField(value: 'new'), key: 'default');
      root.container().control(const TextField(), key: 'name');
    });
    addTearDown(next.dispose);
    expect(next.keyedControls['name']!.value, 'Ada');
    expect(next.keyedControls['default']!.value, 'new');
    expect(next.keyedControls['secret']!.value, '');
    expect(next.keyedControls['range']!.value, 0);
    expect(next.frame, root.frame);
    expect(root.isDisposed, isFalse);
  });

  test('a failed replacement frees only the new tree and keys can be reused', () {
    final original = root.control(const TextField(), key: 'k');
    late NativeElement failed;
    expect(
      () => root.rebuilt((replacement) {
        failed = replacement;
        replacement.control(const TextField(), key: 'k');
        replacement.container().control(const TextField(), key: 'k');
      }),
      throwsStateError,
    );
    expect(failed.isDisposed, isTrue);
    expect(original.isDisposed, isFalse);
    original.dispose();
    expect(root.keyedControls, isEmpty);
    root.control(const TextField(), key: 'k');
  });
}

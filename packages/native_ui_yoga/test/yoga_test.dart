import 'package:native_ui_yoga/native_ui_yoga.dart';
import 'package:test/test.dart';

class _View implements NativeView {
  int measurements = 0;
  @override
  ViewSize get intrinsicSize {
    if (disposed) throw StateError('Measured after disposal');
    measurements++;
    return (width: text.length * 10.0, height: 10);
  }

  bool failNextFrame = false;
  late ViewFrame _frame;
  ViewFrame get frame => _frame;
  @override
  set frame(ViewFrame value) {
    if (failNextFrame) {
      failNextFrame = false;
      throw StateError('frame failed');
    }
    _frame = value;
  }

  @override
  String text = '';
  @override
  void add(NativeView child) {}
  @override
  void activate() {}
  @override
  void dispose() => disposed = true;
  bool disposed = false;
}

class _Platform implements NativePlatform {
  @override
  NativeView container() => _View();
  @override
  NativeView label(String text, {double fontSize = 14}) => _View()..text = text;
  @override
  NativeView button(String title, {required void Function() onPressed}) => _View();
}

void main() {
  setUpAll(Yoga.initialize);

  NativeElement createTree() {
    final root = NativeElement.root(platform: _Platform(), engine: const YogaLayoutEngine());
    addTearDown(root.dispose);
    return root;
  }

  test('root and local builders resolve before native frames are applied', () {
    final root = createTree();
    late NativeElement panel, label;
    var created = 0;
    final widths = <double>[];
    void build(NativeElement tree) {
      tree.layoutBuilder((context, constraints) {
        if (constraints.maxWidth < 350) context.minHeight = 500;
        panel = context.container(
          build: (group) {
            created++;
            group.style
              ..widthPercent = 50
              ..height = 70;
            label = group.label('Nested')..style.height = 20;
            group.layoutBuilder((context, bounds) {
              widths.add(bounds.maxWidth);
              context.style.setPadding(.left, bounds.maxWidth < 175 ? 10 : 20);
            });
          },
        );
      });
    }

    build(root);
    root.layout(width: 300, height: 200);
    expect(root.frame.height, 500);
    expect((label.view as _View).frame.left, 10);
    label.text = 'Edited';
    root.relayout();
    root.layout(width: 400, height: 200);
    expect(root.frame.height, 200);
    expect(widths, [150, 200]);
    expect(created, 1);
    expect(root.children, [panel]);
    expect((label.view as _View).text, 'Edited');
    expect((label.view as _View).frame.left, 20);
    final copy = root.rebuilt(build);
    addTearDown(copy.dispose);
    expect(created, 2);
    expect((label.view as _View).frame.left, 20);
  });

  test('unregister disposed builders and reject conflicting registrations', () {
    final root = createTree();
    final group = root.container();
    var calls = 0;
    group.layoutBuilder((_, _) => calls++);
    expect(() => group.layoutBuilder((_, _) {}), throwsStateError);
    expect(() => group.label('Leaf').layoutBuilder((_, _) {}), throwsStateError);
    root.layout(width: 200, height: 200);
    final initial = calls;
    expect(initial, greaterThan(0));
    group.dispose();
    root.layout(width: 300, height: 200);
    expect(calls, initial);
  });

  test('constrained edits skip Yoga until intrinsic measurement is needed', () {
    final root = createTree();
    final label = root.label('Hi')..style.height = 24;
    final view = label.view as _View;
    root.layout(width: 300, height: 100);
    expect(view.measurements, 0);
    expect(root.style.yoga.hasNewLayout, isFalse);
    label.text = 'Hello';
    expect(view.text, 'Hello');
    expect(view.frame.width, 300);
    expect(view.measurements, 0);
    expect(root.style.yoga.isDirty, isFalse);

    root.style.alignItems = .flexStart;
    root.relayout();
    expect(view.frame.width, 50);
    expect(view.measurements, greaterThan(0));
    label.text = 'Hi';
    expect(view.frame.width, 20);
    root.style.alignItems = .stretch;
    root.relayout();
    label.text = 'Again';
    root.style.alignItems = .flexStart;
    root.relayout();
    expect(view.frame.width, 50);
  });

  test('a constrained edit flushes pending sibling and ancestor changes', () {
    final root = createTree();
    final section = root.container();
    final first = section.label('A')..style.height = 20;
    final second = section.label('B')..style.height = 20;
    root.layout(width: 200, height: 100);
    first.style.yoga.height = 30;
    root.style.setPadding(.left, 10);
    second.text = 'New';
    expect((second.view as _View).frame.top, 30);
    expect((second.view as _View).frame.width, 190);
    section.style.display = .none;
    root.relayout();
    second.text = 'Hidden edit';
    section.style.display = .flex;
    root.layout(width: 250, height: 100);
    expect((second.view as _View).frame.width, 240);
    expect((second.view as _View).text, 'Hidden edit');
    expect(root.style.yoga.hasNewLayout, isFalse);
  });

  NativeElement status(NativeElement root) {
    final row = root.container();
    row.style
      ..height = 32
      ..flexDirection = .row;
    return row.label('Initial');
  }

  test('isolated text frames track full Yoga through edits, clipping and resizing', () {
    final fast = createTree(), full = createTree();
    final labels = <NativeElement>[];
    for (final root in [fast, full]) {
      root.style
        ..setPadding(.horizontal, 12)
        ..gap = 8;
      root.layoutBuilder((_, bounds) {});
      root.container().style.widthPercent = 40;
      labels.add(status(root.container()));
      labels.add(status(root));
    }
    final raw = full.style.yoga;
    for (final width in [340.0, 68.0, 25.0, 0.0, 105.5, 270.0]) {
      for (final root in [fast, full]) {
        root.layout(width: width, height: 140);
      }
      for (final value in ['A', 'Longer text', '', 'A very long message', 'End']) {
        for (final label in labels) {
          label.text = value;
        }
        for (var i = 0; i < 2; i++) {
          expect(labels[i].frame, labels[i + 2].frame, reason: '$width / $value');
          expect((labels[i].view as _View).frame, labels[i + 2].frame);
        }
        fast.relayout();
        expect(raw.isDirty, isFalse);
      }
    }
    expect(labels.first.style.yoga.layout, labels.first.frame);
    expect(fast.style.yoga.isDirty, isFalse);
  });

  test('style edits, siblings and raw handles invalidate local text layout', () {
    final root = createTree();
    final first = status(root);
    final second = status(root);
    root.layout(width: 180, height: 100);
    first.text = 'Hi';
    expect(first.frame.width, 20);
    root.children.first.style.height = 40;
    second.text = 'There';
    expect(second.frame.top, 0);
    expect(root.children.last.frame.top, 40);
    expect(first.frame.height, 40);
    first.text = 'Hello';
    final other = root.children.first.label('B');
    first.text = 'ABC';
    expect(other.frame.left, 30);
    second.text = 'Edit';
    final raw = second.style.yoga;
    expect(raw.layout.width, 40);
    raw.width = 100;
    second.text = 'Long enough';
    expect(second.frame.width, 100);
    root.children.first.style.justifyContent = .center;
    first.text = 'A';
    expect(first.frame.left, 80);
    expect(other.frame.left, 90);
  });

  test('local text updates can retry failed frames and dispose without remeasuring', () {
    final root = createTree();
    final label = status(root);
    final view = label.view as _View;
    root.layout(width: 300, height: 100);
    label.text = 'One';
    view.failNextFrame = true;
    expect(() => label.text = 'Four', throwsStateError);
    root.relayout();
    expect(view.frame.width, 40);
    label.text = 'Two';
    expect(view.frame.width, 30);
    final count = view.measurements;
    label.dispose();
    expect(view.measurements, count);
    root.relayout();
    expect(root.children.single.children, isEmpty);
  });

  test('insets, non-stretch alignment and raw Yoga on a sibling keep full layout', () {
    final root = createTree();
    final label = status(root);
    final row = root.children.single;
    row.style.setPadding(.left, 8);
    root.layout(width: 110, height: 100);
    label.text = 'Longer than the row';
    expect(label.frame.left, 8);
    expect(label.frame.width, 102);
    root.style.alignItems = .flexStart;
    label.text = 'Hi';
    expect(row.frame.width, 28);
    final another = createTree();
    final other = status(another);
    final sibling = another.container();
    another.layout(width: 150, height: 80);
    final handle = sibling.style.yoga;
    handle.height = 42;
    other.text = 'A';
    expect(handle.layout.height, 42);
    expect(other.frame.width, 10);
  });

  test('continuous column resizes match Yoga through padding and clipping', () {
    List<NativeElement> column(NativeElement root) {
      root.style
        ..flexDirection = .column
        ..alignItems = .stretch
        ..setPadding(.horizontal, 12)
        ..gap = 5;
      final group = root.container();
      group.style
        ..setMargin(.horizontal, 4)
        ..setPadding(.left, 8)
        ..setPadding(.right, 6);
      final a = group.label('A')..style.height = 24;
      final b = root.label('B')..style.height = 30;
      b.style.setPadding(.horizontal, 22);
      return [root, group, a, b];
    }

    final actual = column(createTree());
    final reference = column(createTree());
    // An exposed Yoga handle always requires the complete engine pass.
    final raw = reference.first.style.yoga;
    for (final w in <double>[300, 301, 375, 640, 101, 63, 23, 0, 40, 80, 320.5, 400, 420]) {
      actual.first.layout(width: w, height: 130);
      reference.first.layout(width: w, height: 130);
      expect(raw.layout, reference.first.frame);
      for (final (i, element) in actual.indexed) {
        expect(element.frame, reference[i].frame, reason: 'element $i at $w');
        expect((element.view as _View).frame, reference[i].frame);
      }
    }
    final last = actual.last;
    last.text = 'Changed';
    expect((last.view as _View).text, 'Changed');
    expect(last.style.yoga.layout, last.frame);
    expect(last.frame.width, 396);
    last.style.yoga.widthPercent = 50;
    actual.first.layout(width: 440, height: 130);
    expect(last.frame.width, 208);
  });

  test('width reuse yields to edits, removals, height changes and intrinsic sizing', () {
    final root = createTree();
    final a = root.label('One')..style.height = 20;
    final b = root.label('Two')..style.height = 20;
    root.layout(width: 200, height: 120);
    root.layout(width: 230, height: 120);
    a.style.height = 30;
    expect(b.frame.width, 230);
    expect(b.frame.top, 20);
    root.layout(width: 250, height: 120);
    expect(b.frame.top, 30);
    root.layout(width: 280, height: 120);
    a.dispose();
    root.relayout();
    expect(b.frame.top, 0);
    root.layout(width: 320, height: 120);
    final c = root.label('New')..style.height = 30;
    root.layout(width: 330, height: 140);
    expect(c.frame, (left: 0.0, top: 20.0, width: 330.0, height: 30.0));
    root.layout(width: 350, height: 140);
    root.layout(width: 330, height: 180);
    expect((b.view as _View).frame.width, 330);
    root.layout(width: 380, height: 180);
    root.style.alignItems = .flexStart;
    root.relayout();
    expect(c.frame.width, 30);
    c.text = 'Longer';
    expect(c.frame.width, 60);
  });

  test('a failed resize can be retried at the original or requested size', () {
    final root = createTree();
    final a = root.label('One')..style.height = 20;
    final b = root.label('Two')..style.height = 20;
    root.layout(width: 200, height: 100);
    for (final retry in [200.0, 300.0]) {
      (b.view as _View).failNextFrame = true;
      expect(() => root.layout(width: 300, height: 100), throwsStateError);
      root.layout(width: retry, height: 100);
      for (final element in [root, a, b]) {
        expect((element.view as _View).frame.width, retry);
        expect(element.frame.width, retry);
      }
    }
  });

  test('a clean relayout keeps native frames current after viewport changes', () {
    final root = createTree();
    final label = root.label('Hello')..style.height = 20;
    root.layout(width: 200, height: 80);
    root.relayout();
    root.layout(width: 260, height: 80);
    expect((label.view as _View).frame.width, 260);
    root.invalidateMeasurements();
    expect(root.style.yoga.isDirty, isTrue);
    root.relayout();
    expect(root.style.yoga.isDirty, isFalse);
    expect((label.view as _View).frame.width, 260);
  });

  test('explicit Yoga engine applies shared styles and retains its backend on rebuild', () {
    final tree = createTree();
    void build(NativeElement root) {
      root.style
        ..flexDirection = .row
        ..flexWrap = .wrap
        ..setGap(.row, 6)
        ..setPadding(.horizontal, 10);
      root.label('Top').style
        ..widthPercent = 60
        ..height = 30
        ..setMargin(.left, 4);
      root.label('Bottom').style
        ..flexBasisPercent = 50
        ..height = 20;
    }

    build(tree);
    tree.layout(width: 300, height: 200);
    final copy = tree.rebuilt(build);
    addTearDown(copy.dispose);
    for (final root in [tree, copy]) {
      final first = root.children.first;
      final second = root.children.last;
      expect(first.frame.left, 14);
      expect(first.frame.width, 168);
      expect(second.frame.width, 140);
      expect(second.frame.top, 36);
      expect((second.view as _View).frame, second.frame);
      expect(root.style.yoga.children.first, same(first.style.yoga));
      first.style.display = .none;
      root.relayout();
      expect(second.frame.top, 0);
      first.style.display = .flex;
      first.style.maxWidthPercent = 40;
      root.relayout();
      expect(first.frame.width, 112);
      expect(second.frame.left, 126);
    }
  });
}

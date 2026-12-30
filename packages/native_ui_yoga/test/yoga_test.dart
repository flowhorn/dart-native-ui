import 'package:native_ui_yoga/native_ui_yoga.dart';
import 'package:test/test.dart';

class _View implements NativeView {
  @override
  ViewSize get intrinsicSize => (width: 20, height: 10);
  @override
  late ViewFrame frame;
  @override
  String text = '';
  @override
  void add(NativeView child) {}
  @override
  void activate() {}
  @override
  void dispose() {}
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
  test('explicit Yoga engine applies shared styles and retains its backend on rebuild', () async {
    await Yoga.initialize();
    final tree = NativeElement.root(platform: _Platform(), engine: const YogaLayoutEngine());
    addTearDown(tree.dispose);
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

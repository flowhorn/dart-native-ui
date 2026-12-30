import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;

class _Renderer extends ui.FlutterRenderer {
  const _Renderer([this.onBuild]);
  final void Function(ui.FlutterNode)? onBuild;

  @override
  Widget build(BuildContext context, ui.FlutterNode node, Widget? children) {
    onBuild?.call(node);
    if (node is ui.FlutterLabel) return Text(node.text, style: const TextStyle(fontSize: 10));
    return children!;
  }
}

Widget _host(void Function(ui.NativeElement) build, {double width = 300, double scale = 1}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Center(
          child: SizedBox(
            width: width,
            height: 200,
            child: ui.NativeUiHost(renderer: const _Renderer(), build: build),
          ),
        ),
      ),
    );

void main() {
  testWidgets('a label edit only rebuilds the edited leaf', (tester) async {
    late ui.NativeElement label;
    final built = <ui.FlutterNode>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ui.NativeUiHost(
          renderer: _Renderer(built.add),
          build: (root) {
            label = root.label('Old');
            root.label('Other');
          },
        ),
      ),
    );
    built.clear();
    label.text = 'New';
    await tester.pump();
    expect(built, [label.view]);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('Flutter measures labels and applies shared flex styles on resize', (tester) async {
    late ui.NativeElement first, second, row;
    var builds = 0;
    void build(ui.NativeElement root) {
      builds++;
      root.style.setPadding(.all, 10);
      row = root.container();
      row.style
        ..flexDirection = .row
        ..gap = 8
        ..alignItems = .center;
      first = row.label('Hi');
      second = row.label('Rest')..style.flexGrow = 1;
    }

    await tester.pumpWidget(_host(build));
    expect(find.byType(Flex), findsNWidgets(2));
    expect(row.frame.left, 10);
    expect(row.frame.width, 280);
    final original = tester.getSize(find.text('Hi'));
    expect(first.frame.width, original.width);
    expect(second.frame.left, original.width + 8);
    expect(second.frame.width, 280 - 8 - original.width);
    await tester.pumpWidget(_host(build, width: 400, scale: 2));
    expect(builds, 1);
    expect(first.frame.width, original.width * 2);
    expect(second.frame.width, 380 - 8 - first.frame.width);
    first.text = 'Hello';
    await tester.pump();
    expect(second.frame.left, tester.getSize(find.text('Hello')).width + 8);
  });

  testWidgets('nested rows inherit direction and respect child cross-axis constraints', (
    tester,
  ) async {
    late ui.NativeElement first, second, row;
    await tester.pumpWidget(
      _host((root) {
        root.style.direction = .rtl;
        row = root.container();
        row.style
          ..flexDirection = .row
          ..height = 60;
        first = row.label('First');
        first.style
          ..width = 30
          ..maxHeight = 32;
        second = row.label('Second');
        second.style
          ..width = 50
          ..alignSelf = .stretch;
      }),
    );
    expect(first.frame.left, 270);
    expect(first.frame.height, lessThanOrEqualTo(32));
    expect(second.frame.left, 220);
    row.style.alignItems = .center;
    row.relayout();
    await tester.pump();
    expect(second.frame.height, 60);
  });

  testWidgets('wrap, percentages, visibility and margins follow the parent', (tester) async {
    late ui.NativeElement root, first, second;
    await tester.pumpWidget(
      _host((tree) {
        root = tree;
        root.style
          ..flexDirection = .row
          ..flexWrap = .wrap
          ..setGap(.row, 6)
          ..setPadding(.horizontal, 10);
        first = tree.label('Top');
        first.style
          ..widthPercent = 60
          ..height = 30
          ..setMargin(.left, 4);
        second = tree.label('Bottom');
        second.style
          ..flexBasisPercent = 50
          ..height = 20;
      }),
    );
    expect(find.byType(Wrap), findsOneWidget);
    expect(first.frame.left, 14);
    expect(first.frame.width, 168);
    expect(second.frame.width, 140);
    expect(second.frame.top, 36);
    first.style.display = .none;
    root.relayout();
    await tester.pump();
    expect(find.text('Top'), findsNothing);
    expect(first.frame.width, 0);
    expect(second.frame.top, 0);
    first.style.display = .flex;
    first.style.maxWidthPercent = 40;
    root.relayout();
    await tester.pump();
    expect(first.frame.width, 112);
    expect(second.frame.left, 126);
  });
}

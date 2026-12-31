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

Widget _host(
  void Function(ui.NativeElement) build, {
  double width = 300,
  double scale = 1,
  ui.FlutterRenderer renderer = const _Renderer(),
  void Function(ui.NativeElement, double, double)? layout,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
    child: Center(
      child: SizedBox(
        width: width,
        height: 200,
        child: ui.NativeUiHost(renderer: renderer, build: build, layout: layout),
      ),
    ),
  ),
);

void main() {
  testWidgets('resizing reuses widgets until a style or tree change', (tester) async {
    final built = <ui.FlutterNode>[];
    final renderer = _Renderer(built.add);
    late ui.NativeElement root, first, last;
    void build(ui.NativeElement tree) {
      root = tree;
      first = root.label('First')..style.height = 20;
      last = root.label('Last')..style.height = 20;
    }

    await tester.pumpWidget(_host(build, renderer: renderer));
    expect(last.frame.width, 300);
    final flex = tester.widget<Flex>(find.byType(Flex));
    built.clear();
    await tester.pumpWidget(_host(build, width: 400, renderer: renderer));
    expect(last.frame.width, 400);
    expect(built, isEmpty);
    expect(tester.widget<Flex>(find.byType(Flex)), same(flex));
    first.style.height = 40;
    root.relayout();
    await tester.pump();
    expect(last.frame.top, 40);
    first.dispose();
    root.label('Added').style.height = 20;
    await tester.pump();
    expect(last.frame.top, 0);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('First'), findsNothing);
  });

  testWidgets('nested percentages resize through a retained parent', (tester) async {
    late ui.NativeElement first, last;
    void build(ui.NativeElement root) {
      final row = root.container();
      row.style
        ..flexDirection = .row
        ..height = 40
        ..setPaddingPercent(.horizontal, 10)
        ..setGapPercent(.column, 5);
      first = row.label('First')..style.widthPercent = 25;
      last = row.label('Last')..style.flexGrow = 1;
    }

    await tester.pumpWidget(_host(build));
    expect(first.frame.left, 30);
    expect(first.frame.width, 60);
    expect(last.frame.left, 102);
    await tester.pumpWidget(_host(build, width: 400));
    expect(first.frame.left, 40);
    expect(first.frame.width, 80);
    expect(last.frame.left, 136);
    expect(last.frame.width, 224);
  });

  testWidgets('custom layouts can change styles as the viewport changes', (tester) async {
    late ui.NativeElement label;
    void build(ui.NativeElement root) => label = root.label('Dynamic');
    void layout(ui.NativeElement root, double w, double h) {
      root.style.alignItems = .flexStart;
      label.style.width = w < 350 ? 100 : 200;
      root.layout(width: w, height: h);
    }

    await tester.pumpWidget(_host(build, layout: layout));
    expect(label.frame.width, 100);
    await tester.pumpWidget(_host(build, width: 400, layout: layout));
    expect(label.frame.width, 200);
  });

  testWidgets('responsive layout reuses controls and only rebuilds changed branches', (
    tester,
  ) async {
    final built = <ui.FlutterNode>[];
    final renderer = _Renderer(built.add);
    var created = 0;
    late ui.NativeElement tree, panel, first, last;
    void build(ui.NativeElement root) {
      tree = root;
      root.layoutBuilder((context, constraints) {
        panel = context.container(
          build: (group) {
            created++;
            first = group.label('First')..style.width = 70;
            last = group.label('Last')..style.width = 80;
          },
        );
        panel.style
          ..height = 80
          ..gap = 8
          ..alignItems = .flexStart
          ..flexDirection = constraints.maxWidth < 350 ? .column : .row;
      });
    }

    await tester.pumpWidget(_host(build, renderer: renderer));
    expect(last.frame.top, greaterThan(0));
    first.text = 'Edited';
    await tester.pump();
    built.clear();
    await tester.pumpWidget(_host(build, width: 330, renderer: renderer));
    expect(built, isEmpty);
    await tester.pumpWidget(_host(build, width: 400, renderer: renderer));
    expect(last.frame.left, 78);
    expect(built, [tree.view, panel.view]);
    expect(created, 1);
    expect(find.text('Edited'), findsOneWidget);
    expect(tree.children, [panel]);
  });

  testWidgets('nested layout reads local bounds and Flutter inherited widgets', (tester) async {
    late ui.NativeElement child;
    late double width;
    void build(ui.NativeElement root) {
      final group = root.container();
      group.style
        ..widthPercent = 50
        ..height = 60;
      child = group.label('Local')..style.height = 20;
      group.layoutBuilder((context, constraints) {
        width = constraints.maxWidth;
        final scale = MediaQuery.textScalerOf(context.flutterContext).scale(1);
        context.style.setPadding(.left, (width < 175 ? 10 : 20) * scale);
      });
    }

    await tester.pumpWidget(_host(build));
    expect(width, 150);
    expect(child.frame.left, 10);
    await tester.pumpWidget(_host(build, width: 400));
    expect(width, 200);
    expect(child.frame.left, 20);
    await tester.pumpWidget(_host(build, width: 400, scale: 2));
    expect(child.frame.left, 40);
  });

  testWidgets('responsive minimum height follows the viewport and resets', (tester) async {
    late ui.NativeElement tree;
    void build(ui.NativeElement root) {
      tree = root;
      root.layoutBuilder((context, constraints) {
        if (constraints.maxWidth < 350) context.minHeight = 500;
      });
    }

    await tester.pumpWidget(_host(build));
    expect(tree.frame.height, 500);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.pumpWidget(_host(build, width: 400));
    expect(tree.frame.height, 200);
    expect(find.byType(SingleChildScrollView), findsNothing);
  });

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

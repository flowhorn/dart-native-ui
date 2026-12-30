import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;

class TestRenderer extends ui.FlutterRenderer {
  const TestRenderer(this.name, this.height);
  final String name;
  final double height;

  @override
  Size measure(ui.FlutterNode node) => Size(110, height);

  @override
  Widget build(BuildContext context, ui.FlutterNode node, Widget? children) {
    if (node is ui.FlutterContainer) return children!;
    if (node is ui.FlutterLabel) return Text(node.text);
    final control = node as ui.FlutterControl<bool>;
    return GestureDetector(
      onTap: () => control.edit(!control.value),
      child: Text('$name ${control.value}'),
    );
  }
}

void main() {
  testWidgets('a renderer swap keeps the tree, remeasures and forwards edits once', (tester) async {
    late ui.NativeElement tree;
    late ui.ControlElement<bool> toggle;
    final changes = <bool>[];
    void build(ui.NativeElement root) {
      tree = root;
      final label = root.label('Waiting');
      toggle = root.control(
        ui.Toggle(
          onChanged: (value) {
            changes.add(value);
            label.text = 'Received $value';
          },
        ),
        key: 'toggle',
      );
    }

    Widget app(ui.FlutterRenderer renderer) => Directionality(
      textDirection: TextDirection.ltr,
      child: ui.NativeUiHost(renderer: renderer, build: build),
    );
    await tester.pumpWidget(app(const TestRenderer('First', 35)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final first = tree;
    await tester.tap(find.text('First false'));
    expect(changes, [true]);
    await tester.pump();
    expect(find.text('Received true'), findsOneWidget);
    expect(toggle.frame.height, 35);
    await tester.pumpWidget(app(const TestRenderer('Second', 48)));
    expect(tree, same(first));
    expect(find.text('Second true'), findsOneWidget);
    expect(toggle.frame.height, 48);
    final reload = tester.binding.reassembleApplication();
    await tester.pump();
    await reload;
    expect(first.isDisposed, isTrue);
    expect(find.text('Second true'), findsOneWidget);
    toggle.value = false;
    await tester.pump();
    expect(changes, [true]);
    expect(find.text('Second false'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tree.isDisposed, isTrue);
  });
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_ui_components/native_ui_components.dart' as c;
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;

import 'host_test.dart' show TestRenderer;

class _Renderer extends TestRenderer {
  const _Renderer() : super('Toggle', 36);
  @override
  Size measure(ui.FlutterNode node) =>
      node is ui.FlutterContainer ? Size.zero : super.measure(node);
}

class _Panel extends c.StatefulWidget {
  const _Panel();
  @override
  c.State<_Panel> createState() => _PanelState();
}

class _PanelState extends c.State<_Panel> {
  bool enabled = false;
  @override
  c.Widget build(c.BuildContext context) => c.Column(
    children: [
      if (enabled) const c.Text('Active', key: 'label'),
      c.Toggle(key: 'toggle', value: enabled, onChanged: (v) => setState(() => enabled = v)),
      if (!enabled) const c.Text('Inactive', key: 'label'),
    ],
  );
}

void main() {
  testWidgets('a component reorders retained Flutter controls when edited', (tester) async {
    late ui.NativeElement tree;
    void build(ui.NativeElement root) {
      tree = root;
      const _Panel().mount(root);
    }

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ui.NativeUiHost(renderer: const _Renderer(), build: build),
      ),
    );
    final children = tree.children.single.children;
    final toggle = children.first;
    final label = children.last;
    expect(find.text('Inactive'), findsOneWidget);
    await tester.tap(find.text('Toggle false'));
    await tester.pump();
    expect(children, orderedEquals([label, toggle]));
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Toggle true'), findsOneWidget);
    expect(toggle.frame.top, greaterThan(label.frame.top));
    await tester.tap(find.text('Toggle true'));
    await tester.pump();
    expect(children, orderedEquals([toggle, label]));
    expect(toggle.frame.top, lessThan(label.frame.top));
  });
}

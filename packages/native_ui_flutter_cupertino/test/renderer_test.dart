import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_flutter_cupertino/native_ui_flutter_cupertino.dart';

void main() {
  testWidgets('standalone Cupertino app renders Yoga controls and forwards edits', (tester) async {
    final events = <String>[];
    late ui.ControlElement<String> field;
    void build(ui.NativeElement root) {
      final status = root.label('Waiting');
      root.control(ui.Toggle(onChanged: (v) => status.text = v ? 'Enabled' : 'Disabled'));
      field = root.control(ui.TextField(onChanged: events.add));
      root.control(ui.TimePicker(value: DateTime(2026, 6, 18, 9, 30)));
      root.control(const ui.SymbolImage('paperplane.fill'));
      root.control(const ui.SelectableText('Copy me'));
    }

    await tester.pumpWidget(
      CupertinoApp(
        home: CupertinoPageScaffold(
          child: ui.NativeUiHost(renderer: const CupertinoRenderer(), build: build),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Waiting'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.paperplane_fill), findsOneWidget);
    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pumpAndSettle();
    expect(find.text('Enabled'), findsOneWidget);
    final input = find.byType(CupertinoTextField).first;
    await tester.enterText(input, 'draft');
    await tester.pump();
    expect(field.value, 'draft');
    field.value = 'updated';
    await tester.pump();
    expect(find.text('updated'), findsOneWidget);
    expect(events, ['draft']);
    expect(tester.takeException(), isNull);
  });
}

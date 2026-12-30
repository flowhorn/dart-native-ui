import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_flutter_material/native_ui_flutter_material.dart';

void main() {
  testWidgets('standalone Material app renders Yoga controls and forwards edits', (tester) async {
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
      MaterialApp(
        home: Scaffold(
          body: ui.NativeUiHost(renderer: const MaterialRenderer(), build: build),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Waiting'), findsOneWidget);
    expect(find.byIcon(Icons.send), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Enabled'), findsOneWidget);
    final input = find.byType(TextField).first;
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

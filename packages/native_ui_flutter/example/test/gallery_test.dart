import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_ui_flutter_gallery/main.dart';

void main() {
  testWidgets('all gallery pages render with desktop and mobile constraints', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in [const Size(1280, 800), const Size(390, 844)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const GalleryApp());
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      for (final i in [0, 1, 2, 3, 4, 5, 6, 1, 0]) {
        final page = find.byKey(ValueKey('page-$i'));
        await tester.ensureVisible(page);
        await tester.pump();
        await tester.tap(page);
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: 'Page $i at $size');
        if (i == 1) {
          final field = find.byType(EditableText).first;
          await tester.enterText(field, 'Draft name');
          await tester.pump();
          expect(find.text('Draft name'), findsOneWidget);
        }
      }
    }
  });
}

import 'package:cupertino_ui/cupertino_ui.dart' as ios;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:native_ui_flutter_gallery/main.dart';

Future<void> _launch(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  tester.view.physicalSize = size;
  await tester.pumpWidget(const GalleryApp());
  await tester.pump(const Duration(milliseconds: 200));
  expect(tester.takeException(), isNull);
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  for (final size in [const Size(1280, 800), const Size(390, 844)]) {
    testWidgets('all pages render in both styles at $size', (tester) async {
      await _launch(tester, size);
      for (final i in [0, 1, 2, 3, 4, 5, 6, 1, 0]) {
        await _tap(tester, find.byKey(ValueKey('page-$i')));
        for (final style in ['Cupertino', 'Material']) {
          await _tap(tester, find.text(style));
          expect(tester.takeException(), isNull, reason: 'Page $i in $style at $size');
          if (i == 0) {
            expect(find.byType(style == 'Material' ? Slider : ios.CupertinoSlider), findsOneWidget);
          }
        }
      }
    });
  }

  testWidgets('resizing across gallery breakpoints preserves edits and selection', (tester) async {
    await _launch(tester, const Size(1280, 800));
    await _tap(tester, find.byKey(const ValueKey('page-1')));
    final input = find.byType(EditableText).first;
    await tester.enterText(input, 'Draft name');
    final controller = tester.widget<EditableText>(input).controller;
    controller.selection = const TextSelection(baseOffset: 2, extentOffset: 5);
    for (final width in [1024.0, 760.0, 390.0, 1280.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      expect(tester.widget<EditableText>(input).controller, same(controller));
      expect(controller.text, 'Draft name');
      expect(controller.selection, const TextSelection(baseOffset: 2, extentOffset: 5));
    }
  });

  testWidgets('Cupertino picker only shares confirmed changes with Material', (tester) async {
    await _launch(tester, const Size(390, 844));
    await _tap(tester, find.text('Cupertino'));
    for (final button in ['Cancel', 'Done']) {
      await _tap(tester, find.text('Paper plane  ▾'));
      final picker = tester.widget<ios.CupertinoPicker>(find.byType(ios.CupertinoPicker));
      picker.scrollController!.jumpToItem(1);
      await tester.pump();
      await _tap(tester, find.text(button));
      await tester.pump(const Duration(milliseconds: 600));
    }
    expect(find.text('Moon  ▾'), findsOneWidget);
    await _tap(tester, find.text('Material'));
    expect(tester.widget<DropdownButton<int>>(find.byType(DropdownButton<int>)).value, 1);
  });

  testWidgets('style switch preserves edits, stack, tab and live callbacks', (tester) async {
    await _launch(tester, const Size(1280, 800));
    Future<void> tap(String title) => _tap(tester, find.text(title));
    Future<void> page(int i) => _tap(tester, find.byKey(ValueKey('page-$i')));
    tester.widget<Slider>(find.byType(Slider)).onChanged!(0.42);
    await tester.pump();
    await _tap(tester, find.byType(Checkbox));
    await tap('Cupertino');
    expect(tester.widget<ios.CupertinoCheckbox>(find.byType(ios.CupertinoCheckbox)).value, true);
    final slider = tester.widget<ios.CupertinoSlider>(find.byType(ios.CupertinoSlider));
    expect(slider.value, 0.42);
    slider.onChanged!(0.78);
    await tester.pump();
    expect(find.text('78%'), findsOneWidget);
    await page(1);
    final input = find.byType(EditableText).first;
    await tester.enterText(input, 'Draft name');
    await tester.pump();
    final controller = tester.widget<EditableText>(input).controller;
    controller.selection = const TextSelection(baseOffset: 2, extentOffset: 5);
    await tap('Material');
    expect(tester.widget<EditableText>(input).controller, same(controller));
    expect(controller.text, 'Draft name');
    expect(controller.selection, const TextSelection(baseOffset: 2, extentOffset: 5));
    await page(2);
    await tap('Open research folder');
    await tap('Saved');
    await tester.enterText(find.byType(EditableText).first, 'Research notes');
    await tester.pump();
    await tap('Cupertino');
    expect(find.text('Research notes'), findsOneWidget);
    await tap('Open field notes');
    await tap('Material');
    await tap('Back to library');
    await page(1);
    expect(find.text('Draft name'), findsOneWidget);
    await page(0);
    expect(
      tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,
      0.78,
    );
    expect(tester.takeException(), isNull);
  });
}

@TestOn('vm')
library;

import 'dart:ffi';

import 'package:native_ui/native_ui.dart';
import 'package:native_ui_core/apple.dart';
import 'package:test/test.dart';

final class _Measurements {
  int reads = 0, writes = 0;
  double width = 60;
}

final class _Platform extends ApplePlatform {
  _Platform(_Measurements calls, {required bool cache})
    : super(
        onMainThread: () => true,
        cacheLabelSizes: cache,
        createContainer: () => Pointer.fromAddress(1),
        createLabel: (_, _) => Pointer.fromAddress(2),
        setText: (_, _) => calls.writes++,
        measure: (_, out) {
          calls.reads++;
          out[0] = calls.width;
          out[1] = 18;
        },
        attach: (_, _) {},
        setFrame: (_, _, _, _, _) {},
        release: (_) {},
        createGlass: (_) => throw UnimplementedError(),
        createButton: (_, _) => throw UnimplementedError(),
        createControl: (_, _) => throw UnimplementedError(),
        readValue: (_, _) => throw UnimplementedError(),
        writeValue: (_, _) => throw UnimplementedError(),
        retainView: (_) => throw UnimplementedError(),
        press: (_) => throw UnimplementedError(),
      );
}

void main() {
  setUpAll(Yoga.initialize);

  test('status changes always write text and reuse only intrinsic sizes', () {
    final calls = _Measurements();
    final root = NativeElement.root(platform: _Platform(calls, cache: true));
    addTearDown(root.dispose);
    final row = root.container();
    row.style
      ..height = 32
      ..flexDirection = .row;
    final label = row.label('initial');
    root.layout(width: 100, height: 100);
    calls.width = 120;
    label.text = 'longer';
    expect(label.frame.width, 100);
    calls.width = 20;
    label.text = 'ok';
    expect(label.frame.width, 20);
    final reads = calls.reads;
    label.text = 'longer';
    expect(label.frame.width, 100);
    expect(calls.reads, reads);
    expect(calls.writes, 3);

    calls.width = 50;
    root.invalidateMeasurements();
    root.relayout();
    label.text = 'ok';
    expect(label.frame.width, 50);
    expect(calls.reads, greaterThan(reads));
  });

  test('label caches are bounded, per-view and opt-in', () {
    final calls = _Measurements();
    final platform = _Platform(calls, cache: true);
    final a = platform.label('a'), b = platform.label('b');
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    double width(AppleView view, String text) {
      view.text = text;
      return view.intrinsicSize.width;
    }

    expect(width(a, 'A'), 60);
    calls.width = 70;
    expect(width(b, 'A'), 70);
    expect(width(a, 'A'), 60);
    for (var i = 0; i < 8; i++) {
      width(a, '$i');
    }
    expect(width(a, 'A'), 70);
    final long = 'a' * 129;
    expect(width(a, long), 70);
    calls.width = 80;
    expect(width(a, long), 80);
    final plain = _Platform(calls, cache: false).label('');
    addTearDown(plain.dispose);
    expect(width(plain, 'x'), 80);
    calls.width = 90;
    expect(width(plain, 'x'), 90);
    a.dispose();
    expect(() => a.intrinsicSize, throwsStateError);
  });
}

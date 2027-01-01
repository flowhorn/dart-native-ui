import 'dart:convert';

import 'package:native_ui_eval/display.dart';
import 'package:native_ui_eval/gallery.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:test/test.dart';

void main() {
  test('sample order, median and nearest-rank p95', () {
    final timings = Measurements([for (var i = 20; i > 0; i--) i.toDouble()]);
    expect(timings.median, 10.5);
    expect(timings.p95, 19);
    expect(timings.samples.first, 20);
    expect(() => Measurements([]), throwsArgumentError);
    expect(() => Measurements([double.nan]), throwsArgumentError);
    expect(() => Measurements([-1]), throwsArgumentError);
  });

  test('warmups verified and excluded, ratios and raw data survive JSON', () async {
    final suite = EvalSuite(platform: 'test', mode: 'fake', warmup: 1, samples: 3);
    var checks = 0;
    await suite.compare(
      'work',
      baseline: Benchmark(
        sample: (i) => i.toDouble(),
        verify: (_) {
          checks++;
        },
      ),
      nativeUi: Benchmark(sample: (i) async => i * 2.0),
      components: Benchmark(sample: (i) => i * 3.0),
      swiftUI: Benchmark(sample: (i) => i * 4.0),
    );
    final result = jsonDecode(jsonEncode(suite))['results'].single;
    expect(checks, 4);
    expect(result['baseline']['samples'], [1, 2, 3]);
    expect(result['native_ui']['median'], 4);
    expect(result['median_ratio'], 2);
    expect(result['components']['samples'], [3, 6, 9]);
    expect(result['components_to_native_ui'], 1.5);
    expect(result['swiftui']['samples'], [4, 8, 12]);
    expect(result['components_to_swiftui'], .75);
  });

  test('display trajectories agree at 60 Hz and interpolate at 120 Hz', () {
    for (var i = 0; i < 236; i++) {
      final slot = (i + 1) * 2;
      expect(animatedWidth(slot), ControlsPage.widthAt(GalleryOp.animate, i));
      expect(animatedLevel(slot), ControlsPage.levelAt(GalleryOp.animate, i));
      expect(scrollOffset(slot), ControlsPage.offsetAt(i));
      expect((animatedWidth(slot) - animatedWidth(slot - 1)).abs(), 4);
      expect((animatedLevel(slot) - animatedLevel(slot - 1)).abs(), 1 / 128);
      expect((scrollOffset(slot) - scrollOffset(slot - 1)).abs(), 4);
    }
  });

  test('animation changes geometry and control values through both reversals', () {
    var width = ControlsPage.initial, level = .25;
    for (var i = 0; i < 128; i++) {
      final nextWidth = ControlsPage.widthAt(GalleryOp.animate, i);
      final nextLevel = ControlsPage.levelAt(GalleryOp.animate, i);
      expect((nextWidth - width).abs(), 8);
      expect(nextWidth, inInclusiveRange(1032, 1288));
      expect(nextLevel - level, (nextWidth - width) / 512);
      expect(nextLevel, inInclusiveRange(.25, .75));
      width = nextWidth;
      level = nextLevel;
    }
    expect(width, ControlsPage.initial);
    expect(level, .25);
  });

  test('scroll steps reach both viewport edges without repeating a frame', () {
    final end = ControlsPage.height(ControlsPage.narrow) - ControlsPage.viewportHeight;
    var y = 0.0;
    for (var i = 0; i < 236; i++) {
      final next = ControlsPage.offsetAt(i);
      expect((next - y).abs(), 8);
      expect(next, inInclusiveRange(0, end));
      expect(ControlsPage.widthAt(GalleryOp.scroll, i), ControlsPage.narrow);
      y = next;
    }
    expect(ControlsPage.offsetAt(58), end);
    expect(y, 0);
  });

  test('standalone diagnostics exclude warmups and keep paired results separate', () async {
    final suite = EvalSuite(platform: 'test', mode: 'fake', warmup: 1, samples: 2);
    await suite.measure('setter', Benchmark(sample: (i) => i.toDouble()));
    final report = jsonDecode(jsonEncode(suite));
    expect(report['results'], isEmpty);
    expect(report['diagnostics']['setter']['samples'], [1, 2]);
    expect(report['diagnostics']['setter']['median'], 1.5);
  });

  test('failed verification releases the fixture without reporting a result', () async {
    final suite = EvalSuite(platform: 'test', mode: 'fake');
    var disposed = false;
    final broken = Benchmark(
      sample: (_) => 1.0,
      verify: (_) => throw StateError('bad geometry'),
      dispose: () {
        disposed = true;
      },
    );
    await expectLater(suite.compare('work', baseline: broken, nativeUi: broken), throwsStateError);
    expect(disposed, isTrue);
    expect(suite.toJson()['results'], isEmpty);
  });
}

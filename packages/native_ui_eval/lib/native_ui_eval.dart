/// Paired benchmarks with untimed preparation, checks and teardown.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

typedef Sample = FutureOr<double> Function(int iteration);

/// Durations are in microseconds. Index zero starts the warmup sequence.
class Benchmark {
  const Benchmark({required this.sample, this.prepare, this.verify, this.dispose});
  final Sample sample;
  final FutureOr<void> Function()? prepare;
  final FutureOr<void> Function(int iteration)? verify;
  final FutureOr<void> Function()? dispose;
}

double timeSync(void Function() operation) {
  final watch = Stopwatch()..start();
  operation();
  watch.stop();
  return watch.elapsedTicks * 1e6 / watch.frequency;
}

Future<double> timeAsync(Future<void> Function() operation) async {
  final watch = Stopwatch()..start();
  await operation();
  watch.stop();
  return watch.elapsedTicks * 1e6 / watch.frequency;
}

class Measurements {
  Measurements(Iterable<double> values) : samples = List.unmodifiable(values) {
    if (samples.isEmpty || samples.any((v) => !v.isFinite || v < 0)) {
      throw ArgumentError('Expected finite non-negative timings');
    }
  }

  final List<double> samples;
  late final _sorted = samples.toList()..sort();
  double get median => (_sorted[(samples.length - 1) ~/ 2] + _sorted[samples.length ~/ 2]) / 2;
  double get p95 => _sorted[(samples.length * .95).ceil() - 1];

  Map<String, Object> toJson() => {'median': median, 'p95': p95, 'samples': samples};
}

class EvalSuite {
  EvalSuite({required this.platform, required this.mode, this.warmup = 10, this.samples = 50}) {
    if (warmup < 0 || samples < 1) throw ArgumentError('Invalid sample count');
  }

  final String platform;
  final String mode;
  final int warmup;
  final int samples;
  final _results = <Map<String, Object?>>[];
  final _diagnostics = <String, Measurements>{};

  /// An isolated operation outside the paired comparison, using the same
  /// warmup count, sampling and verification rules.
  Future<void> measure(String name, Benchmark benchmark) async {
    final timings = await _run(benchmark);
    _diagnostics[name] = timings;
    print(
      '$platform $name  median / p95 (us)  ${timings.median.toStringAsFixed(2)} / '
      '${timings.p95.toStringAsFixed(2)}',
    );
  }

  Future<Measurements> _run(Benchmark benchmark) async {
    final values = <double>[];
    try {
      await benchmark.prepare?.call();
      for (var i = 0; i < warmup + samples; i++) {
        final duration = await benchmark.sample(i);
        await benchmark.verify?.call(i);
        if (i >= warmup) values.add(duration);
      }
    } finally {
      await benchmark.dispose?.call();
    }
    return Measurements(values);
  }

  /// Each variant uses an independent fixture. Compare optional components
  /// against retained Native UI to isolate the extra work on the same host.
  Future<void> compare(
    String workload, {
    required Benchmark baseline,
    required Benchmark nativeUi,
    Benchmark? components,
    Benchmark? swiftUI,
  }) async {
    final direct = await _run(baseline);
    final wrapped = await _run(nativeUi);
    final ratio = direct.median > 0 ? wrapped.median / direct.median : null;
    final reactive = components == null ? null : await _run(components);
    final overhead = reactive != null && wrapped.median > 0
        ? reactive.median / wrapped.median
        : null;
    final swift = swiftUI == null ? null : await _run(swiftUI);
    final vsSwift = swift != null && swift.median > 0
        ? (reactive ?? wrapped).median / swift.median
        : null;
    _results.add({
      'workload': workload,
      'baseline': direct,
      'native_ui': wrapped,
      'median_ratio': ratio,
      if (swift != null) ...{
        'swiftui': swift,
        if (reactive == null) 'native_ui_to_swiftui': vsSwift else 'components_to_swiftui': vsSwift,
      },
      if (reactive != null) ...{'components': reactive, 'components_to_native_ui': overhead},
    });
    String stats(Measurements m) => '${m.median.toStringAsFixed(2)} / ${m.p95.toStringAsFixed(2)}';
    final swiftStats = swift == null ? '' : '  SwiftUI ${stats(swift)}';
    final extra = reactive == null
        ? ''
        : '  components ${stats(reactive)}  vs native_ui ${overhead?.toStringAsFixed(2) ?? "n/a"}';
    print(
      '$platform $workload  median / p95 (us)  direct ${stats(direct)}  '
      'native_ui ${stats(wrapped)}  ratio ${ratio?.toStringAsFixed(2) ?? "n/a"}$extra$swiftStats',
    );
  }

  Map<String, Object> toJson() => {
    'schema': 1,
    'platform': platform,
    'mode': mode,
    'os': Platform.operatingSystemVersion,
    'dart': Platform.version,
    'unit': 'us',
    'warmup': warmup,
    'samples': samples,
    'results': _results,
    if (_diagnostics.isNotEmpty) 'diagnostics': _diagnostics,
  };

  void save(String path) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('${const JsonEncoder.withIndent("  ").convert(this)}\n');
  }
}

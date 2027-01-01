/// A responsive controls page shared by the AppKit and Flutter runners.
library;

import 'package:native_ui_core/tree.dart';
import 'package:native_ui_signals/native_ui_signals.dart' as c;

import 'native_ui_eval.dart';

enum GalleryOp { mount, resize, stack, controls, update, animate, scroll }

/// Sizes selected to give integer frames with both Yoga and Flutter.
abstract final class ControlsPage {
  static const initial = 1032.0, wide = 1232.0, narrow = 620.0, breakpoint = 840.0;
  static const panels = ['Output', 'Monitor'];
  static const captions = ['Enabled', 'Mute', 'Volume', 'Level', 'Balance', 'Meter'];
  static const controlHeights = [34.0, 28.0, 36.0, 8.0, 36.0, 8.0];
  static const panelHeight = 348.0;
  static const title = 'Controls';
  static String status(bool high) => high ? 'Monitor balance · 75%' : 'Balance · 25%';

  // Step one deterministic frame per sample. Include each endpoint once
  // so every sample changes both the size and value, even after warmup.
  static int _triangle(int i, int span) => span - ((i + 1) % (2 * span) - span).abs();
  static const viewportHeight = 400.0;
  static double offsetAt(int i) => 8.0 * _triangle(i, (height(narrow) - viewportHeight) ~/ 8);

  static double widthAt(GalleryOp op, int i) => switch (op) {
    GalleryOp.animate => initial + 8 * _triangle(i, 32),
    GalleryOp.scroll => narrow,
    GalleryOp.resize when i.isEven => wide,
    GalleryOp.stack when i.isEven => narrow,
    _ => initial,
  };

  static double levelAt(GalleryOp op, int i) => switch (op) {
    GalleryOp.animate => .25 + _triangle(i, 32) / 64,
    GalleryOp.controls || GalleryOp.update when i.isEven => .75,
    _ => .25,
  };

  static double bodyHeight(double width) => width < breakpoint ? 2 * panelHeight + 24 : panelHeight;
  static double height(double width) => 152 + bodyHeight(width);

  static Future<void> run(
    EvalSuite suite, {
    required Benchmark Function(GalleryOp) baseline,
    required Benchmark Function(GalleryOp) nativeUi,
    required Benchmark Function(GalleryOp) components,
    Benchmark Function(GalleryOp)? swiftUI,
  }) async {
    for (final op in GalleryOp.values) {
      await suite.compare(
        'gallery/${op.name}',
        baseline: baseline(op),
        nativeUi: nativeUi(op),
        components: components(op),
        swiftUI: swiftUI?.call(op),
      );
    }
  }
}

abstract class GalleryPage {
  late NativeElement _body;

  void build(NativeElement root, {bool responsive = true}) {
    if (responsive) root.layoutBuilder((_, bounds) => configure(bounds.maxWidth));
    root.style
      ..setPadding(.all, 24)
      ..gap = 16;
    mount(root);
  }

  void configure(double width) {
    _body.style
      ..flexDirection = width < ControlsPage.breakpoint ? .column : .row
      ..height = ControlsPage.bodyHeight(width);
  }

  void mount(NativeElement root);
  void update(double level, {required bool status});
}

class RetainedPage extends GalleryPage {
  late NativeElement _status;
  late ControlElement<double> _slider, _meter;

  @override
  void mount(NativeElement root) {
    root.label(ControlsPage.title, fontSize: 22).style.height = 40;
    _body = root.container()..style.gap = 24;
    for (final name in ControlsPage.panels) {
      final panel = _body.container();
      panel.style
        ..flexBasis = 0
        ..flexGrow = 1
        ..setPadding(.all, 16)
        ..gap = 8;
      panel.label(name, fontSize: 18).style.height = 28;
      for (final (index, caption) in ControlsPage.captions.indexed) {
        final row = panel.container();
        row.style
          ..height = 40
          ..flexDirection = .row
          ..alignItems = .center
          ..gap = 12;
        row.label(caption).style
          ..widthPercent = 25
          ..height = 24;
        final control = switch (index) {
          0 => row.control(const Toggle(value: true)),
          1 => row.control(const Checkbox()),
          2 || 4 => _slider = row.control(Slider(value: 0.25)),
          _ => _meter = row.control(ProgressBar(value: 0.25)),
        };
        control.style.height = ControlsPage.controlHeights[index];
        if (index < 2) {
          control.style.width = index == 0 ? 54 : 28;
        } else {
          control.style
            ..flexBasis = 0
            ..flexGrow = 1;
        }
      }
    }
    final footer = root.container();
    footer.style
      ..flexDirection = .row
      ..height = 32;
    _status = footer.label(ControlsPage.status(false));
  }

  @override
  void update(double level, {required bool status}) {
    _slider.value = _meter.value = level;
    if (status) _status.text = ControlsPage.status(level == .75);
  }
}

/// The same native nodes and constraints as RetainedPage. Only the last
/// slider/meter pair changes in the update workloads.
class ComponentPage extends GalleryPage {
  final _level = c.signal(.25);
  final _high = c.signal(false);

  @override
  void mount(NativeElement root) {
    const c.Text(ControlsPage.title, fontSize: 22).onMount((e) => e.style.height = 40).mount(root);
    c.Container(
      gap: 24,
      children: [
        for (final name in ControlsPage.panels)
          c.Column(
            flex: 1,
            padding: 16,
            gap: 8,
            children: [
              c.Text(name, fontSize: 18).onMount((e) => e.style.height = 28),
              for (final (index, caption) in ControlsPage.captions.indexed)
                c.Row(
                  height: 40,
                  gap: 12,
                  children: [
                    c.Text(caption).onMount(
                      (e) => e.style
                        ..widthPercent = 25
                        ..height = 24,
                    ),
                    _control(index, name == ControlsPage.panels.last).onMount((e) {
                      e.style.height = ControlsPage.controlHeights[index];
                      if (index < 2) {
                        e.style.width = index == 0 ? 54 : 28;
                      } else {
                        e.style
                          ..flexBasis = 0
                          ..flexGrow = 1;
                      }
                    }),
                  ],
                ),
            ],
          ),
      ],
    ).onMount((e) => _body = e).mount(root);
    c.Row(
      height: 32,
      crossAxisAlignment: .stretch,
      children: [c.SignalText(() => ControlsPage.status(_high.value))],
    ).mount(root);
  }

  c.Widget _control(int i, bool last) => switch (i) {
    0 => const c.Toggle(value: true),
    1 => const c.Checkbox(),
    4 when last => c.SignalSlider(_level),
    5 when last => c.SignalProgressBar(_level),
    2 || 4 => const c.Slider(value: .25),
    _ => const c.ProgressBar(value: .25),
  };

  @override
  void update(double level, {required bool status}) {
    _level.value = level;
    if (status) _high.value = level == .75;
  }
}

void buildComponentFeedback(NativeElement root, void Function() onChanged) {
  final level = c.signal(.25);
  c.SignalProgressBar(level).mount(root);
  c.SignalControl<double>(
    level,
    (value, emit) => c.Slider(value: value, onChanged: emit),
    onChanged: (_) => onChanged(),
  ).mount(root);
}

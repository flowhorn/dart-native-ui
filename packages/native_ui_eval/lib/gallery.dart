/// A responsive controls page shared by the AppKit and Flutter runners.
library;

import 'package:native_ui_core/tree.dart';

import 'native_ui_eval.dart';

enum GalleryOp { mount, resize, stack, controls, update }

/// Sizes selected to give integer frames with both Yoga and Flutter.
abstract final class ControlsPage {
  static const initial = 1032.0, wide = 1232.0, narrow = 620.0, breakpoint = 840.0;
  static const panels = ['Output', 'Monitor'];
  static const captions = ['Enabled', 'Mute', 'Volume', 'Level', 'Balance', 'Meter'];
  static const controlHeights = [34.0, 28.0, 36.0, 8.0, 36.0, 8.0];
  static const panelHeight = 348.0;
  static const title = 'Controls';
  static String status(bool high) => high ? 'Monitor balance · 75%' : 'Balance · 25%';

  static double widthAt(GalleryOp op, int i) => switch (op) {
    GalleryOp.resize when i.isEven => wide,
    GalleryOp.stack when i.isEven => narrow,
    _ => initial,
  };

  static bool highAt(GalleryOp op, int i) =>
      (op == GalleryOp.controls || op == GalleryOp.update) && i.isEven;

  static double bodyHeight(double width) => width < breakpoint ? 2 * panelHeight + 24 : panelHeight;
  static double height(double width) => 152 + bodyHeight(width);

  static Future<void> run(
    EvalSuite suite, {
    required Benchmark Function(GalleryOp) baseline,
    required Benchmark Function(GalleryOp) nativeUi,
  }) async {
    for (final op in GalleryOp.values) {
      await suite.compare('gallery/${op.name}', baseline: baseline(op), nativeUi: nativeUi(op));
    }
  }
}

class RetainedPage {
  late NativeElement _body, _status;
  late ControlElement<double> _slider, _meter;

  void build(NativeElement root) {
    root.style
      ..setPadding(.all, 24)
      ..gap = 16;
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

  void configure(double width) {
    _body.style
      ..flexDirection = width < ControlsPage.breakpoint ? .column : .row
      ..height = ControlsPage.bodyHeight(width);
  }

  void layout(NativeElement root, double width, double height) {
    configure(width);
    root.layout(width: width, height: height);
  }

  void update(bool high, {required bool status}) {
    _slider.value = _meter.value = high ? 0.75 : 0.25;
    if (status) _status.text = ControlsPage.status(high);
  }
}

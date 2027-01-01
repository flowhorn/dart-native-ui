import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:native_ui_eval/gallery.dart';
import 'package:native_ui_eval/native_ui_eval.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_flutter_material/native_ui_flutter_material.dart';

final gallerySize = Size(ControlsPage.initial + 256, ControlsPage.height(ControlsPage.narrow));

/// The direct implementation uses only Material and Flutter layout widgets.
class _DirectPage {
  final level = ValueNotifier(0.25);
  final status = ValueNotifier(false);

  Widget label(String text, double size) => Align(
    alignment: Alignment.centerLeft,
    widthFactor: 1,
    heightFactor: 1,
    child: Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: size, height: 1.35),
    ),
  );

  Widget control(int p, int i) {
    Widget buildControl(BuildContext context, double value, Widget? _) {
      final colors = Theme.of(context).colorScheme;
      return switch (i) {
        0 => Switch(value: true, onChanged: (_) {}),
        1 => Checkbox(value: false, onChanged: (_) {}),
        2 || 4 => Slider(value: value, onChanged: (_) {}),
        _ => LinearProgressIndicator(
          value: value,
          borderRadius: BorderRadius.circular(6),
          color: colors.primary,
          backgroundColor: colors.primaryContainer,
        ),
      };
    }

    return p == 1 && i >= 4
        ? ValueListenableBuilder<double>(valueListenable: level, builder: buildControl)
        : Builder(builder: (context) => buildControl(context, .25, null));
  }

  Widget panel(int p) {
    final captions = [for (final text in ControlsPage.captions) label(text, 14)];
    final controls = [for (var i = 0; i < captions.length; i++) control(p, i)];
    final heading = label(ControlsPage.panels[p], 18);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (_, bounds) => Column(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 28, child: heading),
            for (var i = 0; i < captions.length; i++)
              SizedBox(
                height: 40,
                child: Row(
                  spacing: 12,
                  children: [
                    SizedBox(width: bounds.maxWidth * 0.25, height: 24, child: captions[i]),
                    if (i < 2)
                      SizedBox(
                        width: i == 0 ? 54 : 28,
                        height: ControlsPage.controlHeights[i],
                        child: controls[i],
                      )
                    else
                      Expanded(
                        child: SizedBox(height: ControlsPage.controlHeights[i], child: controls[i]),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget build() {
    final panels = [for (var p = 0; p < 2; p++) Expanded(child: panel(p))];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 40, child: label(ControlsPage.title, 22)),
          Expanded(
            child: LayoutBuilder(
              builder: (_, bounds) => Flex(
                direction: bounds.maxWidth + 48 < ControlsPage.breakpoint
                    ? Axis.vertical
                    : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: panels,
              ),
            ),
          ),
          SizedBox(
            height: 32,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: status,
                  builder: (_, high, _) => label(ControlsPage.status(high), 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void dispose() {
    level.dispose();
    status.dispose();
  }
}

class GalleryScene {
  GalleryScene(this.retained, this.responsive, this.components, this.scrolling);
  final bool scrolling;
  final viewport = GlobalKey();
  final scroll = ScrollController(keepScrollOffset: false);
  final bool components;
  final bool responsive;
  final bool retained;
  final key = GlobalKey();
  final width = ValueNotifier(ControlsPage.initial);
  final visible = ValueNotifier(false);
  final direct = _DirectPage();
  late GalleryPage page;

  Widget mount() {
    if (retained) page = components ? ComponentPage() : RetainedPage();
    final content = ValueListenableBuilder<double>(
      valueListenable: width,
      builder: (_, w, child) => SizedBox(
        width: w,
        height: ControlsPage.height(w),
        child: KeyedSubtree(key: key, child: child!),
      ),
      child: retained
          ? ui.NativeUiHost(
              renderer: const MaterialRenderer(),
              build: (root) {
                page.build(root, responsive: responsive);
                if (!responsive) page.configure(ControlsPage.initial);
              },
            )
          : direct.build(),
    );
    if (!scrolling) return content;
    return SizedBox(
      key: viewport,
      width: ControlsPage.narrow,
      height: ControlsPage.viewportHeight,
      child: SingleChildScrollView(
        controller: scroll,
        physics: const ClampingScrollPhysics(),
        child: content,
      ),
    );
  }

  // Set up the environment outside the samples. Both pages are mounted in
  // the same kind of bounded region with the same theme and text metrics.
  Widget shell() => MediaQuery(
    data: MediaQueryData(size: gallerySize),
    child: Localizations(
      locale: const Locale('en'),
      delegates: const [
        DefaultWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
      ],
      child: Theme(
        data: ThemeData(platform: TargetPlatform.macOS),
        child: Material(
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => Align(
                  alignment: Alignment.topLeft,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: visible,
                    builder: (_, shown, _) => shown ? mount() : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  void change(GalleryOp op, int i) {
    switch (op) {
      case GalleryOp.mount:
        visible.value = true;
      case GalleryOp.resize || GalleryOp.stack:
        width.value = ControlsPage.widthAt(op, i);
      case GalleryOp.scroll:
        scroll.jumpTo(ControlsPage.offsetAt(i));
      case GalleryOp.controls || GalleryOp.update || GalleryOp.animate:
        if (op == GalleryOp.animate) width.value = ControlsPage.widthAt(op, i);
        setLevel(ControlsPage.levelAt(op, i), status: op == GalleryOp.update);
    }
  }

  void setLevel(double level, {required bool status}) {
    if (retained) {
      page.update(level, status: status);
    } else {
      direct.level.value = level;
      if (status) direct.status.value = level == .75;
    }
  }

  void verify(GalleryOp op, int i) {
    final root = key.currentContext! as Element;
    final box = root.findRenderObject()! as RenderBox;
    final w = ControlsPage.widthAt(op, i);
    final level = ControlsPage.levelAt(op, i);
    final status = ControlsPage.status(level == .75 && op == GalleryOp.update);
    final stacked = w < ControlsPage.breakpoint;
    final panelWidth = stacked ? w - 48 : (w - 72) / 2;
    final rowWidth = panelWidth - 32;
    final caption = rowWidth / 4;
    var count = 0;
    var labels = 0;
    var foundStatus = false;
    Never fail(String why) => throw StateError('Gallery $op at $w (retained=$retained): $why');

    if (scrolling) {
      final clip = viewport.currentContext!.findRenderObject()! as RenderBox;
      final offset = ControlsPage.offsetAt(i);
      if (scroll.offset != offset ||
          clip.size.height != ControlsPage.viewportHeight ||
          box.localToGlobal(Offset.zero, ancestor: clip).dy != -offset) {
        fail('expected offset $offset, got ${scroll.offset}');
      }
    }

    void visit(Element e) {
      final widget = e.widget;
      if (widget is Text) {
        labels++;
        if (widget.data == status) {
          final text = e.findRenderObject()! as RenderBox;
          final position = text.localToGlobal(Offset.zero, ancestor: box);
          final footerTop = box.size.height - 56;
          if (position.dx != 24 ||
              position.dy < footerTop ||
              position.dy + text.size.height > footerTop + 32 ||
              text.size.width <= 0) {
            fail('invalid status bounds at $position: ${text.size}');
          }
          foundStatus = true;
        }
        return;
      }
      if (widget is Switch ||
          widget is Checkbox ||
          widget is Slider ||
          widget is LinearProgressIndicator) {
        final p = count ~/ 6;
        final row = count++ % 6;
        final value = p == 1 && row >= 4 ? level : .25;
        final matches = switch (row) {
          0 => widget is Switch && widget.value,
          1 => widget is Checkbox && widget.value == false,
          2 || 4 => widget is Slider && widget.value == value,
          _ => widget is LinearProgressIndicator && widget.value == value,
        };
        if (!matches) fail('unexpected control $count: $widget');
        final render = e.findRenderObject()! as RenderBox;
        final actual = render.localToGlobal(Offset.zero, ancestor: box) & render.size;
        final height = ControlsPage.controlHeights[row];
        final expected = Rect.fromLTWH(
          24 + (stacked ? 0 : p * (panelWidth + 24)) + 16 + caption + 12,
          80 + (stacked ? p * 372 : 0) + 52 + row * 48 + (40 - height) / 2,
          row == 0
              ? 54
              : row == 1
              ? 28
              : rowWidth - caption - 12,
          height,
        );
        if (actual != expected) fail('control $count: $actual, expected $expected');
        return;
      }
      e.visitChildren(visit);
    }

    visit(root);
    if (box.size != Size(w, ControlsPage.height(w)) ||
        count != 12 ||
        labels != 16 ||
        !foundStatus) {
      fail('size ${box.size}, $count controls, $labels labels, expected status "$status"');
    }
  }

  void dispose() {
    scroll.dispose();
    visible.dispose();
    width.dispose();
    direct.dispose();
  }
}

typedef Pump = FutureOr<void> Function(Widget? root);

Future<void> runGallery(EvalSuite suite, Pump pump) async {
  Benchmark fixture(
    GalleryOp op,
    bool retained, {
    bool responsive = true,
    bool components = false,
  }) {
    final scene = GalleryScene(retained, responsive, components, op == GalleryOp.scroll);
    if (op == GalleryOp.scroll) scene.width.value = ControlsPage.narrow;
    return Benchmark(
      prepare: () async {
        scene.visible.value = op != GalleryOp.mount;
        await pump(scene.shell());
      },
      sample: (i) {
        final watch = Stopwatch()..start();
        scene.change(op, i);
        final result = pump(null);
        double elapsed() => watch.elapsedTicks * 1e6 / watch.frequency;
        if (result is Future<void>) return result.then((_) => elapsed());
        return elapsed();
      },
      verify: (i) {
        scene.verify(op, i);
        if (op == GalleryOp.mount) {
          scene.visible.value = false;
          return pump(null);
        }
      },
      dispose: () async {
        await pump(const SizedBox.shrink());
        scene.dispose();
      },
    );
  }

  await ControlsPage.run(
    suite,
    baseline: (op) => fixture(op, false),
    nativeUi: (op) => fixture(op, true),
    components: (op) => fixture(op, true, components: true),
  );
  // Both widths stay on the same side of the breakpoint. Keep all percentage
  // calculations and controls, but let Flutter resize the existing widgets.
  await suite.measure(
    'gallery/resize/without-callback',
    fixture(GalleryOp.resize, true, responsive: false),
  );
}

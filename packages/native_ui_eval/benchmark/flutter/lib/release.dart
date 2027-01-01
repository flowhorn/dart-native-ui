import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:native_ui_eval/labels.dart';
import 'package:native_ui_eval/native_ui_eval.dart';

import 'gallery.dart';
import 'scene.dart';

/// Drive build and layout synchronously on the engine without waiting for
/// vsync or sending any frames to the GPU.
class _Surface {
  _Surface(Size size) {
    final bounds = BoxConstraints.tight(size);
    view = RenderView(
      view: WidgetsBinding.instance.platformDispatcher.views.first,
      configuration: ViewConfiguration(logicalConstraints: bounds, physicalConstraints: bounds),
    );
    pipeline.rootNode = view;
    view.prepareInitialFrame();
    pump(const SizedBox.shrink());
  }

  // GlobalKey resolves through the binding's build owner. The render pipeline
  // is offscreen, but the widgets must belong to the real owner.
  final binding = WidgetsBinding.instance;
  BuildOwner get owner => binding.buildOwner!;
  final pipeline = PipelineOwner();
  late final RenderView view;
  RenderObjectToWidgetElement<RenderBox>? root;

  void pump([Widget? widget]) {
    if (widget != null) {
      root = RenderObjectToWidgetAdapter<RenderBox>(
        container: view,
        child: widget,
      ).attachToRenderTree(owner, root);
    }
    // LayoutBuilder defers dirty descendants to the next frame callback.
    // Run that phase before layout. The binding then finalizes the elements.
    binding.handleBeginFrame(null);
    owner.buildScope(root!);
    pipeline.flushLayout();
    binding.handleDrawFrame();
  }

  void verify(LabelScene scene, Operation op, int i) {
    var count = 0;
    RenderParagraph? last;
    void visit(RenderObject object) {
      if (object is RenderParagraph) {
        count++;
        last = object;
      }
      object.visitChildren(visit);
    }

    visit(view);
    final paragraph = last;
    if (count != scene.labels.count ||
        paragraph == null ||
        paragraph.text.toPlainText() != scene.expectedText(op, i) ||
        (paragraph.localToGlobal(Offset.zero, ancestor: view) & paragraph.size) !=
            scene.expectedRect(op, i)) {
      throw StateError(
        'Unexpected ${scene.retained ? "retained" : "direct"} $op sample $i: '
        '$count labels, last text ${paragraph?.text.toPlainText()}, size ${paragraph?.size}',
      );
    }
  }

  Benchmark fixture(
    Labels labels,
    Operation op, {
    required bool retained,
    bool components = false,
  }) {
    final scene = LabelScene(labels, retained: retained, components: components);
    void mount() => pump(scene.mount());
    void clear() => pump(const SizedBox.shrink());
    return Benchmark(
      prepare: op == Operation.mount ? null : mount,
      sample: (i) => timeSync(() {
        if (op == Operation.mount) {
          mount();
        } else {
          scene.change(op, i);
          pump();
        }
      }),
      verify: (i) {
        verify(scene, op, i);
        if (op == Operation.mount) clear();
      },
      dispose: () {
        clear();
        scene.dispose();
      },
    );
  }
}

Future<void> main() async {
  try {
    if (!kReleaseMode) throw StateError('The release benchmark requires a release build.');
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (details) =>
        Error.throwWithStackTrace(details.exception, details.stack ?? StackTrace.current);
    int setting(String key, int fallback) => int.parse(Platform.environment[key] ?? '$fallback');
    final labels = Labels(setting('EVAL_ROWS', 24));
    final suite = EvalSuite(
      platform: 'flutter',
      mode: 'macOS release AOT through layout',
      samples: setting('EVAL_SAMPLES', 30),
      warmup: setting('EVAL_WARMUP', 5),
    );
    final surface = _Surface(Size(Labels.wide, labels.height));
    await labels.run(
      suite,
      baseline: (op) => surface.fixture(labels, op, retained: false),
      nativeUi: (op) => surface.fixture(labels, op, retained: true),
      components: (op) => surface.fixture(labels, op, retained: true, components: true),
    );
    final gallery = _Surface(gallerySize);
    await runGallery(suite, gallery.pump);
    stdout.writeln('EVAL_JSON=${jsonEncode(suite)}');
    await stdout.flush();
    exit(0);
  } catch (error, stack) {
    stderr.writeln('$error\n$stack');
    await stderr.flush();
    exit(1);
  }
}

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:native_ui_eval/display.dart';
import 'package:native_ui_eval/gallery.dart';

import 'gallery.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    exit(1);
  };
  final impl = Platform.environment['EVAL_IMPL'];
  GalleryScene? scene;
  runApp(const SizedBox.shrink());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    runDisplay((phase, i) {
      if (i < 0) {
        final previous = scene;
        final next = scene = GalleryScene(
          impl != 'flutter',
          true,
          impl == 'components',
          phase == Phase.scroll,
        );
        if (phase == Phase.scroll) next.width.value = ControlsPage.narrow;
        next.visible.value = true;
        runApp(KeyedSubtree(key: UniqueKey(), child: next.shell()));
        WidgetsBinding.instance.addPostFrameCallback((_) => previous?.dispose());
        return;
      }
      final current = scene!;
      switch (phase) {
        case Phase.animate:
          current.width.value = animatedWidth(i);
          current.setLevel(animatedLevel(i), status: false);
        case Phase.scroll:
          current.scroll.jumpTo(scrollOffset(i));
        case Phase.input:
          current.change(GalleryOp.update, i);
      }
    });
  });
}

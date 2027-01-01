import 'dart:ffi';
import 'dart:io';

import 'package:native_ui_core/apple.dart' show AppleView;
import 'package:native_ui_eval/display.dart';
import 'package:native_ui_eval/gallery.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> main() => runNativeUi(
  width: 1288,
  height: 500,
  build: (_) {},
  onReady: (window) {
    final canvas = (window.root.view as AppleView).handle;
    final show = driver
        .lookupFunction<
          Void Function(Pointer<Void>, Pointer<Void>, Bool),
          void Function(Pointer<Void>, Pointer<Void>, bool)
        >('showPage');
    final scroll = driver.lookupFunction<Void Function(Double), void Function(double)>('movePage');
    NativeElement? tree;
    late GalleryPage page;
    runDisplay((phase, i) {
      if (i < 0) {
        final previous = tree;
        final root = tree = NativeElement.root();
        page = Platform.environment['EVAL_IMPL'] == 'zero' ? ComponentPage() : RetainedPage();
        page.build(root);
        final width = phase == Phase.scroll ? ControlsPage.narrow : ControlsPage.initial;
        root.layout(width: width, height: ControlsPage.height(width));
        show(canvas, (root.view as AppleView).handle, phase == Phase.scroll);
        previous?.dispose();
        return;
      }
      switch (phase) {
        case Phase.animate:
          tree!.layout(width: animatedWidth(i), height: 500);
          page.update(animatedLevel(i), status: false);
        case Phase.scroll:
          scroll(scrollOffset(i));
        case Phase.input:
          page.update(i.isEven ? .75 : .25, status: true);
      }
    }, container: canvas);
  },
);

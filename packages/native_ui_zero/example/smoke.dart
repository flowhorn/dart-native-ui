import 'dart:async';

import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> main() {
  var pressed = false;
  late NativeElement label;
  late NativeElement button;
  return runNativeUi(
    title: 'Native UI smoke test',
    width: 360,
    build: (root) {
      root.style
        ..alignItems = .center
        ..justifyContent = .center;
      label = root.label('A');
      button = root.button(
        'Change',
        onPressed: () {
          label.text = 'Native button pressed';
          pressed = true;
        },
      );
    },
    onReady: (window) {
      final initial = label.frame;
      button.view.activate();
      if (!pressed) throw StateError('Button callback was deferred');
      if (initial.width <= 0 || label.frame.width <= initial.width) {
        throw StateError('Label was not remeasured');
      }
      final x = label.frame.left;
      window.resize(560, 300);
      if ((label.frame.left - x - 100).abs() > 1) {
        throw StateError('Window resize failed to center the label');
      }
      // A synchronous callback may remove its own control. Any exception
      // still belongs to the zone where the handler was registered.
      final expected = StateError('Test callback');
      Object? caught;
      late NativeElement temporary;
      runZonedGuarded(() {
        temporary = window.root.button(
          'Remove',
          onPressed: () {
            temporary.dispose();
            throw expected;
          },
        );
      }, (error, stack) => caught = error);
      temporary.view.activate();
      if (!identical(caught, expected) || window.root.children.contains(temporary)) {
        throw StateError('Callback disposal or zone handling failed');
      }
      print('AppKit button, disposal, error handling, native measurement and Yoga resize passed.');
      window.close();
    },
  );
}

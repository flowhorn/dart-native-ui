import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:native_ui_appkit/native_ui_appkit.dart' show AppleView;
import 'package:native_ui_zero/native_ui_zero.dart';

typedef Handle = Pointer<Void>;
typedef Completion = Pointer<NativeFunction<Void Function(Int)>>;

Future<void> main() {
  late NativeElement slider, label;
  late ControlElement<double> bar;
  Handle handle(NativeElement e) => (e.view as AppleView).handle;
  return runNativeUi(
    title: 'Callback checks',
    build: (root) {
      slider = root.control(
        Slider(
          max: 100,
          onChanged: (value) {
            bar.value = 1 - value / 100;
            label.text = 'Item ${value.toInt()}';
          },
        ),
      );
      bar = root.control(ProgressBar());
      label = root.label('Waiting');
    },
    onReady: (window) async {
      final result = Completer<int>();
      final complete = NativeCallable<Void Function(Int)>.listener((int n) => result.complete(n));
      final run = DynamicLibrary.open(Platform.environment['NUI_TRACKING_TEST']!)
          .lookupFunction<
            Void Function(Handle, Handle, Handle, Completion),
            void Function(Handle, Handle, Handle, Completion)
          >('runTracking');
      run(handle(slider), handle(bar), handle(label), complete.nativeFunction);
      final matches = await result.future;
      complete.close();
      if (matches == -1) {
        throw StateError('The progress presentation layer did not catch up with the Dart value');
      }
      if (matches != 101) {
        throw StateError('Only $matches/101 updates reached native controls during tracking');
      }
      print('All $matches tracking callbacks and the progress presentation check passed.');
      window.close();
    },
  );
}

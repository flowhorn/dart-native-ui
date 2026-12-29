import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> main() => runNativeUi(
  title: 'Tally',
  width: 380,
  height: 224,
  build: (root) {
    root.style
      ..alignItems = .center
      ..justifyContent = .center
      ..gap = 16;
    var count = 0;
    final value = root.label('0', fontSize: 48);
    void update(int next) {
      count = next;
      value.text = '$count';
    }

    final controls = root.container();
    controls.style
      ..flexDirection = .row
      ..gap = 8;
    controls.button('− 1', onPressed: () => update(count - 1));
    controls.button('Reset', onPressed: () => update(0));
    controls.button('+ 1', onPressed: () => update(count + 1));
  },
);

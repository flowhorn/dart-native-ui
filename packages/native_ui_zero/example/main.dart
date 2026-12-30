import 'package:native_ui_zero/native_ui_zero.dart';

var count = 0;

Future<void> main() => runNativeUi(title: 'Tally', width: 380, height: 224, build: build);

void build(NativeElement root) {
  root.style
    ..alignItems = .center
    ..justifyContent = .center
    ..gap = 16;
  final value = root.label('$count', fontSize: 48);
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
}

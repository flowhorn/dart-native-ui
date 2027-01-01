import 'package:native_ui_components_example/volume.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

void build(NativeElement root) => const VolumeSettings().mount(root);

Future<void> main(List<String> args) => runNativeUi(
  title: 'Volume',
  width: 400,
  height: 330,
  debug: args.contains('--debug'),
  build: build,
);

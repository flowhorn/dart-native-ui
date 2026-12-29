import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

Future<void> main(List<String> args) => build(args, (input, output) async {
  if (!input.config.buildCodeAssets || input.config.code.targetOS != OS.macOS) return;
  await CBuilder.library(
    name: 'native_ui_appkit',
    assetName: 'bindings.dart',
    language: .objectiveC,
    sources: ['src/appkit.m'],
    frameworks: ['Foundation', 'AppKit'],
    flags: ['-fobjc-arc'],
  ).run(input: input, output: output);
  output.dependencies.add(input.packageRoot.resolve('src/controls.h'));
});

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

Future<void> main(List<String> args) => build(args, (input, output) async {
  if (!input.config.buildCodeAssets || input.config.code.targetOS != OS.iOS) return;
  await CBuilder.library(
    name: 'native_ui_uikit_sdk',
    assetName: 'sdk.g.dart',
    language: .objectiveC,
    sources: ['lib/sdk.g.m'],
    frameworks: ['Foundation', 'UIKit'],
    flags: ['-fobjc-arc', '-Wno-unguarded-availability-new'],
  ).run(input: input, output: output);
});

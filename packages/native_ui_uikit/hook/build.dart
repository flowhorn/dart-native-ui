import 'dart:io';
import 'dart:isolate';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

Future<void> main(List<String> args) => build(args, (input, output) async {
  if (!input.config.buildCodeAssets || input.config.code.targetOS != OS.iOS) return;
  final sdk = File(Platform.resolvedExecutable).uri.resolve('../include/');
  final dispatch = (await Isolate.resolvePackageUri(
    Uri.parse('package:native_ui_core/src/nui_dispatch.h'),
  ))!;
  await CBuilder.library(
    name: 'native_ui_uikit',
    assetName: 'bindings.dart',
    language: .objectiveC,
    sources: ['src/uikit.m', sdk.resolve('dart_api_dl.c').toFilePath()],
    includes: [sdk.toFilePath(), dispatch.resolve('.').toFilePath()],
    frameworks: ['Foundation', 'UIKit'],
    flags: ['-fobjc-arc'],
  ).run(input: input, output: output);
  output.dependencies.addAll([
    dispatch,
    dispatch.resolve('nui_values.h'),
    input.packageRoot.resolve('src/controls.h'),
  ]);
});

#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p .dart_tool
export NUI_METAL_TEST="$PWD/.dart_tool/metal_view.dylib"
xcrun clang -dynamiclib -fobjc-arc -framework AppKit -framework QuartzCore -framework Metal \
  packages/native_ui_zero/test/metal_view.m -o "$NUI_METAL_TEST"
dart run packages/native_ui_zero/test/metal_view.dart

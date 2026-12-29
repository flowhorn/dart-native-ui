#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p .dart_tool
export NUI_TRACKING_TEST="$PWD/.dart_tool/tracking.dylib"
xcrun clang -dynamiclib -fobjc-arc -framework AppKit -framework QuartzCore \
  packages/native_ui_zero/test/tracking.m -o "$NUI_TRACKING_TEST"
dart run packages/native_ui_zero/test/tracking.dart

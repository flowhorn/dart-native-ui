#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
support="$(xcrun --sdk macosx --show-sdk-path)/System/iOSSupport"
mkdir -p .dart_tool
xcrun clang -target "$(uname -m)-apple-ios15.0-macabi" -fobjc-arc \
  -iframework "$support/System/Library/Frameworks" -isystem "$support/usr/include" \
  -F "$support/System/Library/Frameworks" -L "$support/usr/lib" \
  -framework UIKit -framework Foundation packages/native_ui_uikit/test/controls.m \
  -o .dart_tool/test_uikit
.dart_tool/test_uikit

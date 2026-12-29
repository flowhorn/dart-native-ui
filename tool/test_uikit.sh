#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
support="$(xcrun --sdk macosx --show-sdk-path)/System/iOSSupport"
mkdir -p .dart_tool
sdk=$(python3 - <<'PYTHON'
from pathlib import Path
import shutil
root = Path(shutil.which('dart')).resolve().parent.parent
print(root if (root / 'include/dart_api_dl.c').is_file() else root / 'bin/cache/dart-sdk')
PYTHON
)
xcrun clang -target "$(uname -m)-apple-ios15.0-macabi" -fobjc-arc \
  -iframework "$support/System/Library/Frameworks" -isystem "$support/usr/include" \
  -F "$support/System/Library/Frameworks" -L "$support/usr/lib" \
  -I "$sdk/include" -I packages/native_ui_core/lib/src "$sdk/include/dart_api_dl.c" \
  -framework UIKit -framework Foundation packages/native_ui_uikit/test/controls.m \
  -o .dart_tool/test_uikit
.dart_tool/test_uikit

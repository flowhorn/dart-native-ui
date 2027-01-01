#!/usr/bin/env bash
set -euo pipefail
out="$1"
cd "$(dirname "$0")"
cc=(xcrun clang -O3 -fobjc-arc -mmacosx-version-min=15)
"${cc[@]}" -c Driver.m -o "$out/driver.o"
"${cc[@]}" -framework AppKit -framework QuartzCore "$out/driver.o" AppKit.m ../appkit/gallery.m -o "$out/appkit-display"
"${cc[@]}" -framework AppKit -framework ScreenCaptureKit -framework CoreVideo -framework CoreMedia Observe.m -o "$out/observe"
if [[ ",${EVAL_TARGETS:-flutter}," =~ ,(flutter|components|retained|zero|zero-retained), ]]; then
  sdk="$(python3 -c 'from pathlib import Path; import shutil; print(Path(shutil.which("flutter")).resolve().parent / "cache/dart-sdk/include")')"
  "${cc[@]}" -framework AppKit -framework QuartzCore -dynamiclib "$out/driver.o" Dart.m -I../../../native_ui_core/lib/src -I"$sdk" "$sdk/dart_api_dl.c" -o "$out/driver.dylib"
fi
xcrun swiftc -swift-version 6 -parse-as-library -target arm64-apple-macosx15.0 -O \
  -D DISPLAY_BENCHMARK -import-objc-header Driver.h ../swiftui/Fixtures.swift "$out/driver.o" -o "$out/swiftui-display"

#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/gallery
dart compile js -O2 -Ddart.vm.product=true packages/native_ui_zero/web/main.dart -o build/gallery/main.dart.js
cp packages/native_ui_zero/web/index.html packages/native_ui_zero/web/gallery.css build/gallery/

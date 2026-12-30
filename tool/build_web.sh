#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/gallery
dart compile js -O2 packages/native_ui_zero/example/web.dart -o build/gallery/main.dart.js
cp web/index.html web/gallery.css build/gallery/

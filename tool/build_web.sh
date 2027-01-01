#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/gallery
dart compile js -O2 -Ddart.vm.product=true examples/gallery/web/main.dart -o build/gallery/main.dart.js
cp examples/gallery/web/index.html examples/gallery/web/gallery.css build/gallery/

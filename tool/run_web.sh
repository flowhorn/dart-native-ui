#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tool/build_web.sh
exec python3 -m http.server "${PORT:-8080}" --bind 127.0.0.1 --directory build/gallery

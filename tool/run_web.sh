#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
case "${1:-}" in
  --debug)
    cd packages/native_ui_zero
    exec dart run webdev serve --web-hot-reload --hostname=127.0.0.1 "web:${PORT:-8080}"
    ;;
  "") tool/build_web.sh ;;
  *) echo "Usage: tool/run_web.sh [--debug]" >&2; exit 64 ;;
esac
exec python3 -m http.server "${PORT:-8080}" --bind 127.0.0.1 --directory build/gallery

#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
out="$PWD/build/eval"
bench="packages/native_ui_eval/benchmark"
mkdir -p "$out"
export EVAL_ROWS="${EVAL_ROWS:-24}" EVAL_SAMPLES="${EVAL_SAMPLES:-30}" EVAL_WARMUP="${EVAL_WARMUP:-5}"

run_flutter() (
  cd "$bench/flutter"
  flutter test --reporter expanded --dart-define="EVAL_OUTPUT=$out/flutter.json" \
    --dart-define="EVAL_ROWS=$EVAL_ROWS" --dart-define="EVAL_SAMPLES=$EVAL_SAMPLES" \
    --dart-define="EVAL_WARMUP=$EVAL_WARMUP" test/labels_test.dart
)

run_appkit() (
  export EVAL_APPKIT="$out/direct.dylib" EVAL_OUTPUT="$out/appkit.json"
  xcrun clang -O3 -fobjc-arc -dynamiclib -framework AppKit "$bench/appkit/baseline.m" -o "$EVAL_APPKIT"
  dart run "$bench/appkit/main.dart"
)

case "${1:-all}" in
  flutter) run_flutter ;;
  appkit) run_appkit ;;
  all)
    run_flutter
    if [[ "$(uname -s)-$(uname -m)" == Darwin-arm64 ]]; then run_appkit; fi
    ;;
  *) echo "Usage: tool/eval.sh [all|appkit|flutter]" >&2; exit 64 ;;
esac

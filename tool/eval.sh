#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
out="$PWD/build/eval"
bench="packages/native_ui_eval/benchmark"
mkdir -p "$out"
export EVAL_ROWS="${EVAL_ROWS:-24}" EVAL_SAMPLES="${EVAL_SAMPLES:-30}" EVAL_WARMUP="${EVAL_WARMUP:-5}"

build_flutter() (
  if [[ "$(uname -s)" != Darwin ]]; then
    echo "The Flutter release runner requires macOS and Xcode." >&2
    exit 1
  fi
  # Generate only the platform scaffold in the ignored build directory.
  local runner="$1"
  if [[ ! -d "$runner/macos" ]]; then
    flutter create --platforms=macos --no-pub --project-name=native_ui_eval_runner \
      --org=org.hippolabs "$runner"
  fi
  cd "$runner"
  cat > pubspec.yaml <<'YAML'
name: native_ui_eval_runner
publish_to: none
environment:
  sdk: ^3.13.0
dependencies:
  flutter:
    sdk: flutter
  native_ui_eval_flutter:
    path: ../../../packages/native_ui_eval/benchmark/flutter
YAML
  echo "export 'package:native_ui_eval_flutter/$2.dart' show main;" > lib/main.dart
  flutter build macos --release
)
run_flutter_release() (
  local runner="$out/flutter_runner"
  build_flutter "$runner" release
  cd "$runner"
  # Export through stdout so the app needs no sandbox file permissions.
  local binary="build/macos/Build/Products/Release/native_ui_eval_runner.app/Contents/MacOS/native_ui_eval_runner"
  "$binary" > results.log
  grep -v '^EVAL_JSON=' results.log || true
  grep '^EVAL_JSON=' results.log | cut -d= -f2- | python3 -m json.tool > report.json
  mv report.json "$out/flutter-release.json"
)

run_flutter() (
  if [[ "$mode" == --release ]]; then
    run_flutter_release
    exit
  fi
  cd "$bench/flutter"
  flutter test --reporter expanded --dart-define="EVAL_OUTPUT=$out/flutter.json" \
    --dart-define="EVAL_ROWS=$EVAL_ROWS" --dart-define="EVAL_SAMPLES=$EVAL_SAMPLES" \
    --dart-define="EVAL_WARMUP=$EVAL_WARMUP" test/labels_test.dart
)

run_appkit() (
  export EVAL_APPKIT="$out/direct.dylib" EVAL_OUTPUT="$out/appkit.json"
  xcrun clang -O3 -fobjc-arc -dynamiclib -framework AppKit "$bench/appkit/baseline.m" "$bench/appkit/gallery.m" -o "$EVAL_APPKIT"
  if [[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ]]; then
    export EVAL_SWIFTUI="$out/swiftui.dylib"
    xcrun swiftc -swift-version 6 -target arm64-apple-macosx15.0 -O -emit-library \
      "$bench/swiftui/Fixtures.swift" -o "$EVAL_SWIFTUI"
  else
    echo "SwiftUI scroll position requires macOS 15. Running AppKit only." >&2
    unset EVAL_SWIFTUI
  fi
  dart run "$bench/appkit/main.dart"
)

mode="${2:-}"
if [[ $# -gt 2 || ( -n "$mode" && ( "$mode" != --release || "$1" == appkit ) ) ]]; then
  echo "Usage: tool/eval.sh [all|appkit|flutter|display] [--release]" >&2
  exit 64
fi
case "${1:-all}" in
  display)
    export EVAL_SECONDS="${EVAL_SECONDS:-4}"
    if [[ "$(uname -s)-$(uname -m)" != Darwin-arm64 || "$(sw_vers -productVersion | cut -d. -f1)" -lt 15 ]]; then
      echo "Display benchmarks require Apple Silicon and macOS 15 or newer." >&2
      exit 1
    fi
    targets=",${EVAL_TARGETS:-flutter},"
    if [[ "$targets" =~ ,(flutter|components|retained), ]]; then
      build_flutter "$out/display_runner" display
    fi
    "$bench/display/build.sh" "$out"
    python3 "$bench/display/run.py" "$out"
    ;;
  flutter) run_flutter ;;
  appkit) run_appkit ;;
  all)
    run_flutter
    if [[ "$(uname -s)-$(uname -m)" == Darwin-arm64 ]]; then run_appkit; fi
    ;;
  *) echo "Usage: tool/eval.sh [all|appkit|flutter|display] [--release]" >&2; exit 64 ;;
esac

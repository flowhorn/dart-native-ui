#!/bin/sh
# Exercise real consumers outside the workspace. Pass template names to run a subset.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d "${TMPDIR:-/tmp}/native_ui_templates.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

# Check the local host on its own. Workspace resolution includes the gallery
# and can hide dependencies that a standalone app should never have.
mkdir "$tmp/host_only"
cat > "$tmp/host_only/pubspec.yaml" <<EOF
name: host_only
publish_to: none
environment:
  sdk: ^3.13.0
dependencies:
  native_ui_zero:
    path: "$PWD/packages/native_ui_zero"
EOF
(
  cd "$tmp/host_only"
  dart pub get
  if grep -E '^  (native_ui_(gallery|components|signals)|webdev|build_runner):' pubspec.lock; then
    echo "Unexpected dependency in the standalone Zero host" >&2
    exit 1
  fi
)

if [ "$#" -eq 0 ]; then
  set -- zero web flutter_material flutter_cupertino
fi
for kind in "$@"; do
  app="$tmp/sample_$kind"
  dart tool/create.dart "$kind" "$app"
  (
    cd "$app"
    case "$kind" in
      flutter_*) flutter pub get ;;
      *) dart pub get ;;
    esac
    if grep -E '^  native_ui_gallery:|^    source: path$' pubspec.lock; then
      echo "Starter must be independent of the gallery and local paths" >&2
      exit 1
    fi
    dart analyze
    case "$kind" in
      zero) dart run bin/smoke.dart ;;
      web) dart test -p chrome ;;
      flutter_*)
        if grep -E '^  (native_ui_yoga|yoga):' pubspec.lock; then
          echo "Flutter starter pulled in Yoga" >&2
          exit 1
        fi
        flutter test --no-pub ;;
    esac
  )
done

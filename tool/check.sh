#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get
dart format --output=none --set-exit-if-changed packages example/lib example/test
flutter analyze --no-pub --fatal-infos

# Each component needs its own asset manifest, including Material shaders.
for package in packages/flutter_debug_dock packages/flutter_debug_dock_dio example; do
  (cd "$package" && flutter test --no-pub --reporter expanded)
done

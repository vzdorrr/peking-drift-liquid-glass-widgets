#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repository_dir="$(cd "$script_dir/.." && pwd)"
flutter_executable="$(command -v flutter)"
bundled_dart="$(dirname "$flutter_executable")/cache/dart-sdk/bin/dart"
cd "$repository_dir"

# This upstream file is intentionally kept byte-identical to the tracked
# Peking Drift 0.19.5 baseline. Dart 3.12 would only reflow its formatting.
find lib test example/lib \
  -type f \
  -name '*.dart' \
  ! -path 'lib/widgets/surfaces/shared/tab_bar_drag_gesture_mixin.dart' \
  -print0 \
  | xargs -0 "$bundled_dart" format --output=none --set-exit-if-changed

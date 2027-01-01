#!/usr/bin/env bash
# Copies the canonical mock data (shared/mock-data) and audio samples
# (shared/audio-samples) into the SwiftUI resources and triggers the Android
# asset sync. The Android project syncs everything else from shared/
# (images, icons, fonts) as well.
# Run from anywhere:  ./shared/scripts/sync-mock-data.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$ROOT/shared/mock-data"
AUDIO="$ROOT/shared/audio-samples"

# copy <data-dest> <audio-dest>
copy() {
  local data="$1" audio="$2"
  if [ -d "$(dirname "$data")" ]; then
    mkdir -p "$data" "$audio"
    cp "$SRC"/*.json "$data"/
    cp "$AUDIO"/*.m4a "$audio"/ 2>/dev/null || true
    echo "✓ $data"
    echo "✓ $audio"
  fi
}

copy "$ROOT/swiftui/Audiobook/Resources/MockData" "$ROOT/swiftui/Audiobook/Resources/Audio"
# Android: a Gradle task copies mock data, covers, images, icons, fonts and audio
# (and converts the SVG icons to vector drawables). It also runs on every build.
if [ -x "$ROOT/android-compose/gradlew" ]; then
  (cd "$ROOT/android-compose" && ./gradlew -q :app:syncSharedAssets) && echo "✓ $ROOT/android-compose/app/src/synced"
fi

# Add more platforms here as they are added, e.g.:
# copy "$ROOT/react-native/assets/mock-data" "$ROOT/react-native/assets/audio"
# copy "$ROOT/flutter/assets/mock-data" "$ROOT/flutter/assets/audio"

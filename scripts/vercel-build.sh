#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="3.47.4"
FLUTTER_SHA256="5b45f0ceda99b9bebdc873e7e69f6450aeb4c30f454b505e2e62fc9255a907d3"
FLUTTER_DIR="${HOME}/.cache/flutter-${FLUTTER_VERSION}"
FLUTTER_ARCHIVE="${TMPDIR:-/tmp}/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"

if ! command -v flutter >/dev/null 2>&1; then
  mkdir -p "$FLUTTER_DIR"
  curl --fail --location --retry 3 "$FLUTTER_URL" --output "$FLUTTER_ARCHIVE"
  if ! printf '%s  %s\n' "$FLUTTER_SHA256" "$FLUTTER_ARCHIVE" | sha256sum --check --status; then
    echo "Flutter SDK archive checksum verification failed" >&2
    exit 1
  fi
  tar -xf "$FLUTTER_ARCHIVE" --strip-components=1 -C "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
git config --global --add safe.directory "$FLUTTER_DIR"
flutter --version
flutter pub get
flutter build web --release

test -f build/web/index.html

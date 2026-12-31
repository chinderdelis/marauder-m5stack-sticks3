#!/usr/bin/env bash
# Clone ESP32 Marauder at the locked commit and apply this port's patches.
# Result: ESP32Marauder-src/, a ready-to-build working tree.
set -euo pipefail
cd "$(dirname "$0")/.."
LOCK=upstream.lock
REPO=$(awk -F': ' '/^repository:/{print $2}' "$LOCK")
COMMIT=$(awk -F': ' '/^commit:/{print $2}' "$LOCK")
SRC=ESP32Marauder-src

if [ -d "$SRC" ]; then
  echo "Removing existing $SRC"
  rm -rf "$SRC"
fi

git clone "https://github.com/$REPO.git" "$SRC"
git -C "$SRC" checkout -q "$COMMIT"

for p in patches/*.patch; do
  echo "Applying $p"
  git -C "$SRC" -c user.name=builder -c user.email=builder@localhost am --whitespace=nowarn "../$p" || {
    echo "Patch failed to apply: $p" >&2
    git -C "$SRC" am --abort || true
    exit 1
  }
done

echo "Ready: $SRC (at $(git -C "$SRC" rev-parse --short HEAD))"

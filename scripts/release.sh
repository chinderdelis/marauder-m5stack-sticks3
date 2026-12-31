#!/usr/bin/env bash
# Publish the image in dist/ on a GitHub release, after checking its content.
# Creates the release, or replaces the assets and notes of an existing one.
# Usage: scripts/release.sh <tag> <title> <notes-file>
set -euo pipefail
[ $# -eq 3 ] || { sed -n '2,4p' "$0"; exit 2; }
TAG=$1 TITLE=$2 NOTES=$(realpath "$3")
cd "$(dirname "$0")/.."
REPO=chinderdelis/marauder-m5stack-sticks3
( cd dist && sha256sum -c SHA256SUMS )
META=$(mktemp); trap 'rm -f "$META"' EXIT
printf '%s\n' "$TAG" "$TITLE" > "$META"
FILES=(dist/marauder_m5sticks3_FULL.bin dist/SHA256SUMS)
scripts/check-artifacts.sh "${FILES[@]}" "$NOTES" "$META"
if gh release view "$TAG" -R "$REPO" >/dev/null 2>&1; then
  gh release upload "$TAG" "${FILES[@]}" -R "$REPO" --clobber
  gh release edit "$TAG" -R "$REPO" --title "$TITLE" --notes-file "$NOTES"
else
  gh release create "$TAG" "${FILES[@]}" -R "$REPO" --title "$TITLE" --notes-file "$NOTES"
fi

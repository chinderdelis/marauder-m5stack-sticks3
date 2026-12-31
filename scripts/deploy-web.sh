#!/usr/bin/env bash
# Publish the web flasher on Cloudflare Pages with the image in dist/.
# dist/ comes from a release's downloaded assets (there is no scripts/build.sh output yet
# for this release; see docs/known-issues.md).
# Publishing needs wrangler, already logged in to the Cloudflare account. --force keeps
# wrangler on Pages; without it recent versions deploy a Worker instead.
# With --prepare the image is only copied, to test the page locally.
set -euo pipefail
cd "$(dirname "$0")/.."
DIST=${1:-dist}
[ "$DIST" = "--prepare" ] && DIST=dist
( cd "$DIST" && sha256sum -c --ignore-missing SHA256SUMS )
cp "$DIST/marauder_m5sticks3_FULL.bin" web/firmware/
if [ "${1:-}" = "--prepare" ] || [ "${2:-}" = "--prepare" ]; then
  echo "Image copied. Test with: python3 -m http.server -d web 8080"
  exit 0
fi
wrangler pages deploy web --project-name marauder-m5stack-sticks3 --branch main --commit-dirty=true --force

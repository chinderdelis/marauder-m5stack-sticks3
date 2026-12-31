#!/usr/bin/env bash
# Write the firmware built by scripts/build.sh (or downloaded from a release) to the board.
# This erases the whole flash, including any saved settings.
# Usage: PORT=/dev/ttyACM0 scripts/flash.sh [path-to-dist]
set -euo pipefail
cd "$(dirname "$0")/.."
DIST=${1:-dist}
PORT=${PORT:-/dev/ttyACM0}
command -v esptool >/dev/null || { echo "esptool not found (pip install esptool, v5 or later)"; exit 1; }
[ -f "$DIST/marauder_m5sticks3_FULL.bin" ] || { echo "Missing $DIST/marauder_m5sticks3_FULL.bin"; exit 1; }
( cd "$DIST" && sha256sum -c --ignore-missing SHA256SUMS )
esptool --chip esp32s3 --port "$PORT" --baud 921600 write-flash 0x0 "$DIST/marauder_m5sticks3_FULL.bin"
echo "Done. Press the power button once to start the firmware."

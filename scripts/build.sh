#!/usr/bin/env bash
# Build the StickS3 firmware from the bootstrapped source (scripts/bootstrap.sh).
# Downloads the Arduino ESP32 core and the pinned libraries on first run.
# Output: dist/ (merged image, split segments, SHA256SUMS).
set -euo pipefail
cd "$(dirname "$0")/.."
LOCK=upstream.lock
SRC=ESP32Marauder-src
[ -d "$SRC" ] || { echo "Run scripts/bootstrap.sh first"; exit 1; }

FQBN=$(awk -F'"' '/factory:/{print $2}' "$LOCK")
TFT_SETUP=$(awk -F': ' '/tft_setup_header:/{print $2}' "$LOCK")
TFT_ESPI_REF=$(awk -F': ' '/tft_espi:/{print $2}' "$LOCK")
CORE_VER=$(awk -F': ' '/arduino_esp32_core:/{print $2}' "$LOCK")
NIMBLE_VER=$(awk -F': ' '/nimble_arduino:/{print $2}' "$LOCK")

DATA_DIR=${ARDUINO_DIRECTORIES_DATA:-$HOME/.cache/marauder-sticks3-build/data}
DL_DIR=${ARDUINO_DIRECTORIES_DOWNLOADS:-$HOME/.cache/marauder-sticks3-build/downloads}
W=$(mktemp -d)
trap 'rm -rf "$W"' EXIT

export ARDUINO_DIRECTORIES_DATA="$DATA_DIR" ARDUINO_DIRECTORIES_DOWNLOADS="$DL_DIR"
export ARDUINO_DIRECTORIES_USER="$W/user"
export ARDUINO_NETWORK_CONNECTION_TIMEOUT=600s

command -v arduino-cli >/dev/null || { echo "arduino-cli not found in PATH"; exit 1; }

if [ ! -d "$DATA_DIR/packages/esp32/hardware/esp32/$CORE_VER" ]; then
  arduino-cli core update-index --additional-urls \
    "https://espressif.github.io/arduino-esp32/package_esp32_index.json"
  arduino-cli core install "esp32:esp32@$CORE_VER" --additional-urls \
    "https://espressif.github.io/arduino-esp32/package_esp32_index.json"
fi

L="$W/libs"; mkdir -p "$L"
clone_lib() { # <dest-name> <git-url> <ref>
  git clone --depth 1 --branch "$3" "$2" "$L/$1" 2>/dev/null || \
  git clone --depth 1 "$2" "$L/$1"
}
clone_lib TFT_eSPI https://github.com/Bodmer/TFT_eSPI.git "$TFT_ESPI_REF"
clone_lib NimBLE-Arduino https://github.com/h2zero/NimBLE-Arduino.git "$NIMBLE_VER"
cp -r "$SRC/libraries/Adafruit_TCA8418" "$L/"

rm -f "$L/TFT_eSPI/User_Setup_Select.h"
cp "$SRC"/User*.h "$L/TFT_eSPI/"
sed -i "s|^//#include <$TFT_SETUP>|#include <$TFT_SETUP>|" "$L/TFT_eSPI/User_Setup_Select.h"
grep -qx "#include <$TFT_SETUP>" "$L/TFT_eSPI/User_Setup_Select.h" || {
  echo "Failed to select $TFT_SETUP in TFT_eSPI"; exit 1; }

SKETCH="$W/sketch/esp32_marauder"
mkdir -p "$W/sketch"
cp -r "$SRC/esp32_marauder" "$SKETCH"

arduino-cli compile --fqbn "$FQBN" --libraries "$L" --build-path "$W/out" \
  --warnings none --build-property "compiler.cpp.extra_flags=-DMARAUDER_M5STICKS3" \
  "$SKETCH"

mkdir -p dist
cp "$W/out/esp32_marauder.ino.merged.bin"      dist/marauder_m5sticks3_FULL.bin
( cd dist && sha256sum ./*.bin > SHA256SUMS )
echo "Built. See dist/ and dist/SHA256SUMS"
echo "Note: this is a fresh build, not the exact image released with v1.23.0+sticks3.1."
echo "Re-test on hardware before trusting it as much as a release asset (see NOTE.md for why)."

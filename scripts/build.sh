#!/usr/bin/env bash
# Build the StickS3 firmware from the bootstrapped source (scripts/bootstrap.sh).
# Downloads the Arduino ESP32 core and the pinned libraries on first run.
# Output: dist/marauder_m5sticks3_FULL.bin and dist/SHA256SUMS.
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

# Same two changes to the core that the upstream workflow makes; the firmware does not link without them.
PLATFORM="$DATA_DIR/packages/esp32/hardware/esp32/$CORE_VER/platform.txt"
grep -q 'zmuldefs' "$PLATFORM" || \
  sed -i 's/compiler.c.elf.extra_flags=/compiler.c.elf.extra_flags=-Wl,-zmuldefs /' "$PLATFORM"
find "$DATA_DIR/packages/esp32/tools" -path '*esp32-arduino-libs*' -name cpp_flags \
  -exec sed -i 's/-fexceptions/-fno-exceptions/g' {} +

# Libraries and versions from the upstream workflow (.github/workflows/build_parallel.yml).
L="$W/libs"; mkdir -p "$L"
clone_lib() { # <dest-name> <github-repository> <tag>
  git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$3" "https://github.com/$2.git" "$L/$1"
}
clone_lib TFT_eSPI            Bodmer/TFT_eSPI                   "$TFT_ESPI_REF"
clone_lib NimBLE-Arduino      h2zero/NimBLE-Arduino             "$NIMBLE_VER"
clone_lib ESP32Ping           marian-craciunescu/ESP32Ping      1.6
clone_lib AsyncTCP            ESP32Async/AsyncTCP               v3.4.8
clone_lib MicroNMEA           stevemarple/MicroNMEA             v2.0.6
clone_lib ESPAsyncWebServer   ESP32Async/ESPAsyncWebServer      v3.8.1
clone_lib XPT2046_Touchscreen PaulStoffregen/XPT2046_Touchscreen v1.4
clone_lib lv_arduino          lvgl/lv_arduino                   3.0.0
clone_lib JPEGDecoder         Bodmer/JPEGDecoder                1.8.0
clone_lib Adafruit_NeoPixel   adafruit/Adafruit_NeoPixel        1.12.0
clone_lib ArduinoJson         bblanchon/ArduinoJson             v6.18.2
clone_lib LinkedList          ivanseidel/LinkedList             v1.3.3
clone_lib EspSoftwareSerial   plerup/espsoftwareserial          8.1.0
clone_lib Adafruit_BusIO      adafruit/Adafruit_BusIO           1.15.0
clone_lib Adafruit_MAX1704X   adafruit/Adafruit_MAX1704X        1.0.2
cp -r "$SRC/libraries/Adafruit_TCA8418" "$L/"

rm -f "$L/TFT_eSPI/User_Setup_Select.h"
cp "$SRC"/User*.h "$L/TFT_eSPI/"
sed -i "s|^//#include <$TFT_SETUP>|#include <$TFT_SETUP>|" "$L/TFT_eSPI/User_Setup_Select.h"
grep -qx "#include <$TFT_SETUP>" "$L/TFT_eSPI/User_Setup_Select.h" || {
  echo "Failed to select $TFT_SETUP in TFT_eSPI"; exit 1; }

SKETCH="$W/sketch/esp32_marauder"
mkdir -p "$W/sketch"
cp -r "$SRC/esp32_marauder" "$SKETCH"

# Keep local paths out of the binary
MAP="-ffile-prefix-map=$W=/build -ffile-prefix-map=$DATA_DIR=/toolchain"
arduino-cli compile --fqbn "$FQBN" --libraries "$L" --build-path "$W/out" \
  --warnings none --build-property "compiler.cpp.extra_flags=-DMARAUDER_M5STICKS3 $MAP" \
  --build-property "compiler.c.extra_flags=$MAP" --build-property "compiler.S.extra_flags=$MAP" \
  "$SKETCH"

mkdir -p dist
cp "$W/out/esp32_marauder.ino.merged.bin"      dist/marauder_m5sticks3_FULL.bin
( cd dist && sha256sum ./*.bin > SHA256SUMS )
echo "Built. See dist/ and dist/SHA256SUMS"
echo "Note: a fresh build is not byte-identical to the released image; test it on your board."

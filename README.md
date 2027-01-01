# ESP32 Marauder for M5Stack StickS3

Unofficial board-support port of [ESP32 Marauder](https://github.com/justcallmekoko/ESP32Marauder) to the M5Stack StickS3 (ESP32-S3, 135x240 display, two keys).

## Install from your browser

### **[Open the web flasher](https://marauder-m5stack-sticks3.pages.dev)**

No tools to install: the page writes the firmware over USB.

1. Open the page with **Chrome or Edge on a computer**.
2. Connect the StickS3 with a USB data cable.
3. Press **Install**. This **erases any settings already on the board**; an update path that keeps them is planned for the next release (see [docs/known-issues.md](docs/known-issues.md)).
4. Pick the serial port and confirm. If the port does not appear, hold the power button until the green LED blinks and try again.
5. When writing ends, press the power button once. Marauder's menu opens on the screen.

To be able to go back to the previous firmware, [make a backup first](docs/flashing.md).

ESP32 Marauder is developed by Just Call Me Koko and contributors. All of the firmware's features are their work; this repository only adds what is needed to run it on one more board. It is a community project and is not affiliated with or endorsed by Just Call Me Koko, M5Stack or Espressif.

- Upstream project: <https://github.com/justcallmekoko/ESP32Marauder>
- Upstream documentation/wiki: <https://github.com/justcallmekoko/ESP32Marauder/wiki>
- Upstream request for this board (closed without a reply): [justcallmekoko/ESP32Marauder#1199](https://github.com/justcallmekoko/ESP32Marauder/issues/1199)

This port has not (yet) been proposed upstream as a pull request. It is published here so the
board can be used in the meantime. See [Status](#status) and
[docs/known-issues.md](docs/known-issues.md).

## Status

| | |
|---|---|
| Upstream base | `develop` at commit [`52b7e1d`](https://github.com/justcallmekoko/ESP32Marauder/commit/52b7e1dbb9abdcd62a1264a942153b5d552c1420) (see `upstream.lock`) |
| Toolchain | Arduino ESP32 core 3.3.4, TFT_eSPI V2.5.34, NimBLE-Arduino 2.3.8 |
| Release | `v1.23.0+sticks3.2` |
| Patches | 2, in `patches/` |
| Application size | about 1.73 MB of a 1.92 MB application partition (88%) |
| Hardware tested on | one M5Stack StickS3 |

## What works on this board

| Feature | State |
|---|---|
| Display, both keys, menus | tested |
| Boot on battery, without USB connected | tested |
| Battery level (M5PM1) | tested |
| Wi-Fi scanning, sniffing and attacks | tested (serial console) |
| Bluetooth scanning, Apple BLE spam payloads | tested (serial console) |
| BLE spam `google`, `flipper` | no reboot in a 90 s run |
| BLE spam `windows`, `samsung`, `all` | reboot the board (upstream bug, see below) |
| Settings saved across reboot | tested |
| microSD on an external module | enabled, not tested (no module available) |
| GPS, infrared, audio | not enabled by this port |

One upstream bug, **not specific to this board**, reboots the device for those Bluetooth spam
payloads. See
[docs/known-issues.md](docs/known-issues.md). Full test log:
[docs/tested-features.md](docs/tested-features.md).

## Requirements

- An M5Stack StickS3 and a USB data cable;
- for the [web flasher](#install-from-your-browser): Chrome or Edge on a computer;
- for the command line: [esptool](https://github.com/espressif/esptool) 5 or later (`pip install esptool`);
- to build from source: `git`, Python 3, and [Arduino CLI](https://arduino.github.io/arduino-cli/). `build.sh` downloads the Arduino ESP32 core and the libraries.

## Installation

The simplest way is the [web flasher](#install-from-your-browser). The alternatives are below.

Writing the full image replaces the firmware on the board and erases its settings. To be able to go back, make a backup first: see [docs/flashing.md](docs/flashing.md).

### Write the prebuilt firmware

Download `marauder_m5sticks3_FULL.bin` and `SHA256SUMS` from the [Releases page](https://github.com/chinderdelis/marauder-m5stack-sticks3/releases). This is the only image this release ships: it writes the whole flash and erases any existing settings. Then:

```sh
sha256sum -c --ignore-missing SHA256SUMS
esptool --chip esp32s3 -p /dev/ttyACM0 write-flash 0x0 marauder_m5sticks3_FULL.bin
```

### Or build from source

```sh
git clone https://github.com/chinderdelis/marauder-m5stack-sticks3.git
cd marauder-m5stack-sticks3
./scripts/bootstrap.sh   # clone ESP32 Marauder at the locked commit and apply the patch
./scripts/build.sh       # binary and SHA256SUMS in dist/
PORT=/dev/ttyACM0 ./scripts/flash.sh   # write dist/marauder_m5sticks3_FULL.bin
```

A build from source is a fresh compile, not the exact bytes of the released image (see
[docs/known-issues.md](docs/known-issues.md) for why two builds from the same source are not
byte-identical). It has not been re-tested on hardware by this project after each such rebuild.

If the port does not appear, hold the power button with USB connected until the green LED blinks. After writing, press it once to start the firmware.

## Usage

### Keys

| Key | Action |
|---|---|
| KEY1 (front) | Select |
| KEY2 (side) | Down |

The power button is handled by the M5PM1 power chip: one press restarts the board, two presses turn it off.

### Serial console

Connect to the USB port at 115200 baud. `help` lists the commands. Commands used while testing
this port are listed in [docs/tested-features.md](docs/tested-features.md).

### microSD card

The board has no slot, but a 3.3 V SPI module can be wired to the Hat2-Bus connector at the top.
Wiring is in [docs/sd-card.md](docs/sd-card.md). This has not been tested with a physical module.

### Caution

Scan or test only networks and devices you own or are authorised to test.

## How the port works

A single patch (`patches/0001-Add-M5Stack-StickS3-board-support.patch`) adds the
`MARAUDER_M5STICKS3` board target:

- ST7789 display setup matching the board's wiring (`User_Setup_marauder_m5sticks3.h`)
- Two-key navigation (KEY1/KEY2), modeled on the upstream M5StickC Plus target
- A small, independent driver for the M5PM1 power chip (`esp32_marauder/M5PM1.{h,cpp}`):
  powers up the display and peripheral rail on boot, and reads the battery voltage
- An external SPI microSD module on the Hat2-Bus connector (SCK 5, MISO 4, MOSI 6, CS 7)
- Registration in `installer/targets.json` and the upstream build workflows, plus a
  hardware-contract test (`tools/test_m5sticks3_hardware.py`), matching how other boards are
  registered upstream

Pins are in [docs/pinout.md](docs/pinout.md), hardware notes in [docs/hardware.md](docs/hardware.md).

## Repository layout

```text
patches/        the port, as one patch on top of the locked upstream commit
scripts/        bootstrap.sh, build.sh, flash.sh, check-artifacts.sh, deploy-web.sh, release.sh
web/            web flasher page, published on Cloudflare Pages
docs/           hardware, pinout, flashing, SD card, tested features, known issues
upstream.lock   upstream repository, branch, commit and toolchain versions
LICENSE         MIT, the same as ESP32 Marauder
NOTICE.md       origin of the code
```

`scripts/bootstrap.sh` creates `ESP32Marauder-src/` and `scripts/build.sh` creates `dist/`; both are ignored by git.

## Known issues

See [docs/known-issues.md](docs/known-issues.md). Please report problems with this board in this repository's issues, not to the upstream project, unless asked to.

## License

MIT, the same as ESP32 Marauder. See `LICENSE` and `NOTICE.md`.

## Credits

- [chinderdelis](https://github.com/chinderdelis): the M5Stack StickS3 board support and the web flasher;
- [Just Call Me Koko](https://github.com/justcallmekoko), author of ESP32 Marauder, and its contributors;
- [ESP Web Tools](https://github.com/esphome/esp-web-tools), used by the web flasher.

StickS3 port by [Antonino Albanese (chinderdelis)](https://github.com/chinderdelis).

---

## Italiano

Porting non ufficiale di ESP32 Marauder per la scheda M5Stack StickS3. Installazione dal browser:
apri <https://marauder-m5stack-sticks3.pages.dev> con Chrome o Edge, collega la scheda via USB e
premi *Install* (cancella le impostazioni; un modo per aggiornare senza cancellarle arriverà con
la prossima release). Provati su hardware:
schermo, tasti, avvio senza cavo, Wi-Fi, Bluetooth, batteria e impostazioni salvate. Non provata:
la microSD (serve un modulo esterno). Un bug di Bluetooth non legato a questa scheda è descritto in
[docs/known-issues.md](docs/known-issues.md). Dettagli completi nella sezione in inglese sopra.

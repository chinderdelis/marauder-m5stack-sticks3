# Known issues

## BLE Spam crashes the board for some payloads (not specific to this board)

`blespam -t windows`, `-t google`, `-t samsung`, `-t flipper`, and `attack`'s
"all payloads" variant reboot the board a second or two after starting.

This is an upstream bug, already reported and reproduced independently on
different hardware: [justcallmekoko/ESP32Marauder#1740](https://github.com/justcallmekoko/ESP32Marauder/issues/1740).
The code path (`WiFiScan::executeBLESpam()` in `esp32_marauder/WiFiScan.cpp`)
is unmodified by this port; `blespam -t sourapple` and `-t applejuice`,
which use a different, throttled code path, do not crash.

This port does not attempt to fix it: a fix belongs upstream, in the shared
Bluetooth code, not in a board-support patch. Please track issue #1740
rather than filing it again here.

## Factory variant without serial-over-USB (`CDCOnBoot=cdc` disabled)

This port's upstream build matrix convention (matching the M5Cardputer ADV
target) would normally leave `CDCOnBoot` off. That variant was built but
never flashed to a physical board: the released `marauder_m5sticks3_FULL.bin`
uses `CDCOnBoot=cdc` instead, which has been tested and confirmed to boot
both with and without the USB cable connected. If you need the
serial-off variant, build it yourself with `scripts/build.sh` after editing
`upstream.lock`'s `board_fqbn.factory` to drop `,CDCOnBoot=cdc`.

## No "update" install path yet

This release only ships the factory image (`marauder_m5sticks3_FULL.bin`), which erases all
settings on every install. A split update image (bootloader + partitions + application, which
keeps settings) was prepared but not included: rebuilding it produced a binary that was not
byte-identical to the already hardware-tested factory image. `esptool image-info` on both builds
showed the large, address-mapped code segment (IROM, about 1.3 MB) was identical in both; only
about 128 bytes of data placement differed, consistent with the compiler embedding the absolute
path of the build directory (which was a different length in each build) rather than with any
change in behavior. Rather than publish an
update image that had not itself been re-tested on hardware, this release ships only the
already-tested factory image. The update path will be built, flashed and confirmed on hardware
before it is offered in a future release.

## microSD not tested

See [sd-card.md](sd-card.md#not-tested-on-hardware-by-this-port).

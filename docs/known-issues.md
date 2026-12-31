# Known issues

## BLE Spam crashes the board for some payloads (not specific to this board)

`blespam -t windows`, `-t samsung` and `-t all` reboot the board about a second after
starting. `-t google` and `-t flipper` use the same code path but did not reboot it in a
90-second run each.

This is an upstream bug, already reported and reproduced independently on
different hardware: [justcallmekoko/ESP32Marauder#1740](https://github.com/justcallmekoko/ESP32Marauder/issues/1740).
The code path (`WiFiScan::executeBLESpam()` in `esp32_marauder/WiFiScan.cpp`)
is unmodified by this port; `blespam -t sourapple` and `-t applejuice`,
which use a different, throttled code path, do not crash.

This port does not fix it yet: the fix belongs in the shared Bluetooth code, not in a
board-support patch. One attempt, throttling the NimBLE init/deinit cycle to once per second
as the Apple payload does, was tested on the StickS3: `samsung` still rebooted the board,
only later, so it is not included.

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
settings on every install. An update image that keeps them will be added in a future release,
after it has been tested on hardware.

## microSD not tested

See [sd-card.md](sd-card.md#not-tested-on-hardware-by-this-port).

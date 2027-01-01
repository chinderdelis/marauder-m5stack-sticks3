# Known issues

## BLE Spam crash (fixed in `v1.23.0+sticks3.2`)

`blespam -t windows`, `-t samsung` and `-t all` used to reboot the board about a second
after starting (`-t google` and `-t flipper` used the same code path but did not reboot
it). This was an upstream bug, reported and reproduced independently on different
hardware: [justcallmekoko/ESP32Marauder#1740](https://github.com/justcallmekoko/ESP32Marauder/issues/1740).

Root cause, found with live JTAG/GDB debugging on an M5Stack StickS3: NimBLE-Arduino's
internal housekeeping timer (`ble_hs_timer`) is not fully stopped by `NimBLEDevice::deinit()`.
Calling `deinit()` immediately followed by `init()`, as these payloads did on every single
call, let the next host task run an already-queued timer event with a now-cleared callback
pointer, crashing with `Guru Meditation Error (InstrFetchProhibited)` at address zero.

Fix, applied in `patches/0002-Fix-BLE-spam-crash-by-not-tearing-down-the-BLE-stack.patch`:
these payloads now share a single init/deinit gate and keep the BLE stack initialized across
calls, tearing it down and back up only about once a second instead of on every packet, the
same pattern the unaffected `Apple` payload already used. Tested on the StickS3: `samsung`
and `windows` for 30-90 seconds each, `all` for 120 seconds, with no regressions on
`sourapple`, `applejuice`, `google`, `flipper`, `sniffbt` and `scanall`.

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

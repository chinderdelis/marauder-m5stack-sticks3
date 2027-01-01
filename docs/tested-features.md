# Tested features

Tested on one M5Stack StickS3, firmware built from this port's locked
upstream commit, variant with `CDCOnBoot=cdc` (serial-over-USB enabled; see
[../README.md](../README.md) for why that variant was chosen).

The serial commands below were all run on the released image, as were the display, key and
battery-boot checks.

## Confirmed on the physical board

- Boot, display (image, colors, orientation), both buttons (KEY1 select,
  KEY2 down)
- Boot on battery, without the USB cable connected

## Confirmed over the serial console (`/dev/ttyACM0`, 115200 baud)

One command at a time, each followed by `stopscan`, watching for an
unexpected reset. "Confirmed" means the command ran without crashing the board; attack commands
were run without selected targets and their radio output was not measured.

- `scanall`, `sniffbeacon`, `sniffprobe`, `sniffpwn`, `sniffpinescan`,
  `sniffmultissid`, `sniffdeauth`, `sniffpmkid`, `sniffsae`, `sniffraw`,
  `wardrive` (reports "GPS not supported", as expected: this port does not
  enable GPS), `recon wifi`, `recon ble`, `packetcount`, `remoteid scan`,
  `mactrack`, `arpscan`
- `attack -t quiet/csa/sae/beacon/deauth/probe/rickroll/funny/ridbcast/badmsg/sleep`
- `sniffbt -t airtag/ibeacon/flipper/flock/meta`, `sniffskim`, `blerp -s`
- `blespam -t sourapple`, `blespam -t applejuice`, `blespam -t google`,
  `blespam -t flipper`, `blespam -t samsung`, `blespam -t windows`,
  `blespam -t all` (the last three used to crash the board: fixed in
  `v1.23.0+sticks3.2`, see `docs/known-issues.md`)
- `led -p rainbow`, `brightness -s 5`, `backupstatus`, `ls /`,
  `geofence list`, `ssid`, `evilportal`
- Battery level reporting (M5PM1), settings persisted across `reboot`
  (`settings -s ChanHop enable`, confirmed after reboot, then reverted)
- Boot with no SD module connected (reports `SD Card NOT Supported`, no crash)

## Not tested

- microSD card read/write (no module available; wiring in
  [sd-card.md](sd-card.md))
- The factory variant without `CDCOnBoot=cdc` (built, never flashed; see
  [known-issues.md](known-issues.md))
- GPS, infrared, audio: not enabled by this port at all

See [known-issues.md](known-issues.md) for the one problem found, which is
not specific to this board.

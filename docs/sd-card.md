# microSD card

The StickS3 has no onboard slot. This port enables a microSD card over SPI
on an external module, wired to the board's Hat2-Bus connector:

| SD module pin | StickS3 GPIO |
|---|---|
| SCK  | 5 |
| MISO | 4 |
| MOSI | 6 |
| CS   | 7 |

These pins match the convention already used by M5 Launcher and Bruce for
this board, so existing StickS3 SD modules/cables should work unchanged.

**Not tested on hardware by this port** (no SD module was available during
testing): the firmware starts up correctly with nothing connected on those
pins (`SD Card NOT Supported` is printed and the rest of the firmware runs
normally), but reading or writing an actual card has not been confirmed.
Please open an issue in this repository if you try it, with the module
model and the result.

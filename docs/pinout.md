# Pinout (as used by this port)

| Function | GPIO |
|---|---|
| Display MOSI | 39 |
| Display SCLK | 40 |
| Display CS   | 41 |
| Display DC   | 45 |
| Display RST  | 21 |
| Display backlight (BL) | 38 |
| KEY1 (front button, menu select) | 11 |
| KEY2 (side button, menu down) | 12 |
| M5PM1 SDA | 47 |
| M5PM1 SCL | 48 |
| SD module SCK  | 5 |
| SD module MISO | 4 |
| SD module MOSI | 6 |
| SD module CS   | 7 |

The SD pins follow the convention already used by other community firmware
for this board (M5 Launcher, Bruce), for compatibility with existing SD
modules/cables wired for the StickS3's Hat2-Bus connector; see
[sd-card.md](sd-card.md).

Not wired by this port: infrared, Grove connector (G9/G10), audio codec
(ES8311), accelerometer (BMI270).

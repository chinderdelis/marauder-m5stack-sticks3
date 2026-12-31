# Hardware

## Board

- M5Stack StickS3
- SoC: ESP32-S3-PICO-1-N8R8, dual-core Xtensa LX7, 240 MHz
- Flash: 8 MB
- PSRAM: 8 MB Octal (not used by this port: the build disables PSRAM in the
  Arduino board option, `PSRAM=disabled`, matching the upstream M5Cardputer
  ADV build; nothing in this port depends on it)
- Display: ST7789P3, 135x240
- Buttons: KEY1 (front, GPIO11), KEY2 (side, GPIO12)
- Power management IC: M5PM1, I2C address 0x6E, on SDA=GPIO47, SCL=GPIO48
- No microSD slot

Source: M5Stack's own StickS3 documentation
(<https://docs.m5stack.com/en/core/StickS3>) and M5PM1 datasheet.

## Display wiring (ST7789, SPI)

| Signal | GPIO |
|---|---|
| MOSI | 39 |
| SCLK | 40 |
| CS   | 41 |
| DC   | 45 |
| RST  | 21 |
| BL (backlight) | 38 |

The panel is 135x240 but is wired/driven the same way as the M5StickC
Plus/Plus2 panel already supported upstream (same driver, same orientation
handling in Marauder's UI layer).

## Power-up sequence (M5PM1)

The LCD's power rail and the rest of the board peripherals are switched by
the M5PM1 chip's GPIO2 output, not by the ESP32-S3 directly. Before the
display is initialized, this port (`esp32_marauder/M5PM1.cpp`) performs:

1. Keep the M5PM1's I2C bus awake (register `0x09` = `0x00`) and disable its
   watchdog (register `0x0A` = `0x00`).
2. Enable the charger, DCDC and LDO power rails (register `0x06`, bits 0-2).
3. Configure M5PM1 GPIO2 as a plain, push-pull output, and drive it high.
4. Wait 100 ms before the display is touched.

Battery voltage is read from the M5PM1's `VBAT_L`/`VBAT_H` registers
(`0x22`/`0x23`), a 16-bit little-endian millivolt value, and converted to a
percentage the same way the other battery-backed boards in Marauder already
do (linear between 3300 mV = 0% and 4150 mV = 100%).

These register addresses and the power-on sequence were cross-checked
against M5Stack's own M5Unified/M5GFX library source for the StickS3 board
profile (`src/board_detect/m5/pmic_ops.hpp`, function `sticks3_power_on`,
and `src/utility/power/M5PM1_Class.inl`), to confirm the register map and
bit meanings — no code was copied from that library; this port talks to the
M5PM1 directly over `Wire`, independently of M5Unified/M5GFX (see
`../NOTICE.md`).

## microSD

The board has no onboard slot. An external SPI module can be wired to the
StickS3's Hat2-Bus connector. See [sd-card.md](sd-card.md).

## Known differences from the M5StickC Plus/Plus2 this port is modeled on

- No AXP192/TP4054 battery IC: battery comes from the M5PM1 instead
  (`HAS_M5PM1`, not `HAS_AXP192`/`HAS_TP4057`).
- GPS, infrared and audio are not wired or enabled in this port.

# Flashing and backup

## Back up the current firmware first

Writing the factory image (`marauder_m5sticks3_FULL.bin`, offset `0x0`)
erases the whole flash, including whatever firmware and settings are on the
board now. To be able to go back:

```sh
esptool --chip esp32s3 --port /dev/ttyACM0 --baud 921600 \
  --after no-reset read-flash 0 0x800000 backup-before.bin
```

This reads all 8 MB of flash (a few minutes). Keep `backup-before.bin` in a
safe place; it is a full image, including Wi-Fi credentials stored by
whatever firmware was on the board.

To restore it later:

```sh
esptool --chip esp32s3 --port /dev/ttyACM0 --baud 921600 \
  write-flash 0x0 backup-before.bin
```

## Entering download mode

Connect the StickS3 with a USB data cable. Hold the power button until the
green LED blinks, then release it. If a port still does not appear, try a
different USB cable/port (some are charge-only).

## Installation

This release ships a single image, `marauder_m5sticks3_FULL.bin`, written at
offset `0x0` (bootloader, partition table and application together). It
**always erases** whatever settings are stored on the board, from this
firmware or any other. An update path that keeps existing settings is
planned for the next release; see [known-issues.md](known-issues.md).

From the command line:

```sh
esptool --chip esp32s3 --port /dev/ttyACM0 --baud 921600 \
  write-flash 0x0 marauder_m5sticks3_FULL.bin
```

After writing, press the power button once to start the firmware.

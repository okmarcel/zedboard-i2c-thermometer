ADT7420 temperature sensor module emulator for testing purposes, running on a Raspberry Pi Pico 2 WH (RP2350).

Designed to replace the physical Pmod TMP2 sensor during FPGA development and hardware testing.

## Requirements

- Raspberry Pi Pico 2 W/WH
- ARM GNU Toolchain
- CMake
- Picotool

## Building

Initialize the Pico SDK submodule and build the firmware:

```sh
git submodule update --init --recursive
cmake -B build
cmake --build build -j
```

## Flashing

Connect the Pico in BOOTSEL mode and run:

```sh
picotool load -v -x build/adt7420_emulator.uf2
```

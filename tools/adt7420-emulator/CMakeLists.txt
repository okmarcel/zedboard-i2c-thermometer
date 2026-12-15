cmake_minimum_required(VERSION 3.21)

set(PICO_BOARD pico2_w CACHE STRING "Target board")

include(pico-sdk/pico_sdk_init.cmake)

project(adt7420_emulator LANGUAGES C CXX ASM)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

pico_sdk_init()

add_executable(adt7420_emulator
    src/main.c
	src/adt7420.c
	src/i2c_slave.c
)

target_link_libraries(adt7420_emulator PRIVATE
    pico_stdlib
	hardware_adc
	hardware_sync
    hardware_i2c
    pico_i2c_slave
)

pico_enable_stdio_usb(adt7420_emulator 1)
pico_enable_stdio_uart(adt7420_emulator 0)

pico_add_extra_outputs(adt7420_emulator)

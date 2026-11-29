# ZedBoard I2C Thermometer

An FPGA-based digital thermometer implemented in SystemVerilog using the ZedBoard
development board and the Digilent TMP2 temperature sensor.

## System Architecture

![System Architecture](docs/system_architecture.svg)

The system consists of the following components:
- I2C Master - handles communication with the temperature sensor, including
  register read and write operations.
- Temperature Controler - manages sensor identification, configuration, and periodic
  temperature measurements using a finite state machine.
- AXI4-Lite Master - handles communication with the AXI UART Lite peripheral.
- AXI UART Lite - provides serial communication between the FPGA and the host computer.
- Host Application - a Python application responsible for receiving and interpreting
  temperature measurements.

## Hardware

- ZedBoard development board (Xilinx Zynq-7000 XC7Z020 SoC)
- Digilent Pmod TMP2 temperature sensor (ADT7420)
- FTDI FT232 USB-to-UART interface

# Neural XOR - HLS4ML Example on Zybo 7000

>"Your scientists were so preoccupied with whether or not they **could** that they didn't stop to think if they **should**."

This repo contains two projects/modules: 
The first is a simple XOR neural network, to demonstrate: the Keras model, to HLS, to RTL pipeline provided by [HLS4ML]{https://fastmachinelearning.org/hls4ml/}. 
The second is an extension of the project to support the PS of targeted zybo-7000 board for sending the input bits via UART.

The project uses HDL on Git (Hog) for packaging and building, `uv` for its wonderful python management and the python clients for vitis and vivado.

## Basic pipeline

```
Keras XOR model -> hls4ml generates fixed-point C++ -> Vitis HLS synthesises Verilog RTL -> Hog runs Vivado to build the bitstream -> Zybo runs XOR via switches and an LED or via ARM and USB-UART.
```

## Repo Layout
```
ml/                 Keras XOR model and hls4ml conversion/synthesis python scripts.
src/                Verilog for the two ways to use the same NN module, PL only switches and LEDs, and through the PS using AXI.
bd/zybo_uart.tcl    Builds the UART project's processing system, AXI connections, clocks and resets.
Top/                Hog project definitions. zybo_nn builds the switches demo. zybo_uart builds with the PS. list/ names build inputs; the UART Tcl hooks locate the board preset and generate the top-level wrapper.
Hog/                Git submodule containing the build tool. ./Hog/Do is the entry point.
sim/                Testbenches.
sw/                 Vitis platform/app build scripts, JTAG launch scripts and xor_server.c firmware.
zybo-xor.py         Linux command-line client for the ARM/PS setup.

Git Ignored, but forever in our hearts:
Projects/           Generated HLS RTL, Vivado projects, Vitis platform and ARM executables. 
bin/                Hog build outputs, including bitstreams, hardware exports and timing reports.
```

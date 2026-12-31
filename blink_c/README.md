# Blink LD0 from C code

The circuit only connects the ARM processor to the LED:
`processor -> AXI bus -> AXI GPIO -> LD0 (pin N20)`. The blinking is in `main.c`:
two quick flashes, then a 1 s pause, and a "heartbeat N" message each time.

## Status (2026-12-29)
Builds in Vivado/Vitis 2026.1. Loaded over JTAG: heartbeat messages arrive every
1.5 s, as the code intends, and the user confirmed the double flash on LD0.
Written to QSPI flash and verified by reading back; boot from flash not yet confirmed.

## Repeat it with commands
From the repo root, with the T7 drive plugged in and the board on:

    source /mnt/t7/Xilinx/2026.1/Vivado/settings64.sh
    source /mnt/t7/Xilinx/2026.1/Vitis/settings64.sh
    ./blink_c/build.sh               # everything, about 3 minutes
    xsdb blink_c/run_jtag.tcl        # temporary load, flash untouched

After changing only `main.c`, skip Vivado:

    vitis -s blink_c/vitis_build.py
    cp blink_c/build/vitis/app/build/app.elf blink_c/build/app.elf
    xsdb blink_c/run_jtag.tcl

To keep it after power-off: set JP2 to JTAG, power-cycle, then

    bootgen -arch zynq -image blink_c/build/boot.bif -w on -o blink_c/build/BOOT.bin
    ./blink_c/flash.sh

(`bootgen` is only needed after changing `main.c` alone.) Then set JP2 to QSPI
and power-cycle.

Messages: `/dev/ttyUSB1`, 115200 baud. (`ttyUSB0` is the JTAG side and
disappears while the Xilinx tools use it.)

## Lessons
- xil_printf must go to `ps7_uart_1`. With the default, `ps7_uart_0`, nothing
  reached the computer and the program was found stuck sending a character.
- Reading the GPIO register returned 0 throughout one test; don't rely on it to
  tell whether the LED is on. Use the messages or look at the LED.
- A JTAG load is temporary. With JP2 on QSPI, power-cycling starts whatever is
  in flash.

## Do it in the Vivado and Vitis windows
Picture guide, tested click by click on 2026-12-29 up to running on the board:
[docs/gui_guide](../docs/gui_guide/README.md).

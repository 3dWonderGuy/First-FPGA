#!/usr/bin/env bash
# Builds leds/build/: leds.bit, app.elf, fsbl.elf and BOOT.bin.
# First source settings64.sh for Vivado and Vitis. Does not touch the board.
set -euo pipefail
cd "$(dirname "$0")/.."
out=leds/build
rm -rf "$out"
mkdir -p "$out"
vivado -mode batch -source leds/vivado.tcl -journal $out/vivado.jou -log $out/vivado.log
vitis -s leds/vitis_build.py
cp "$(find $out/vitis/plat -name fsbl.elf | head -n 1)" $out/fsbl.elf
cp "$(find $out/vitis/plat -name ps7_init.tcl | head -n 1)" $out/ps7_init.tcl
cp $out/vitis/app/build/app.elf $out/app.elf
cat > $out/boot.bif <<BIF
the_ROM_image:
{
    [bootloader] $out/fsbl.elf
    $out/leds.bit
    $out/app.elf
}
BIF
bootgen -arch zynq -image $out/boot.bif -w on -o $out/BOOT.bin
ls -l $out/BOOT.bin

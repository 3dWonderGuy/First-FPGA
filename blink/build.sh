#!/usr/bin/env bash
# Builds build/BOOT.bin. Add "flash" to also write it to the board's QSPI flash.
# First load the tools: source <install dir>/Vivado/<ver>/settings64.sh (and Vitis)
set -euo pipefail
cd "$(dirname "$0")/.."

for tool in vivado vitis bootgen; do
    command -v "$tool" >/dev/null || { echo "$tool not found: source settings64.sh first"; exit 1; }
done

rm -rf build
mkdir -p build

vivado -mode batch -source blink/vivado.tcl -journal build/vivado.jou -log build/vivado.log
vitis -s blink/vitis_build.py

fsbl=$(find build/vitis/plat -name fsbl.elf | head -n 1)
[ -n "$fsbl" ] || { echo "fsbl.elf was not built"; exit 1; }
cp "$fsbl" build/fsbl.elf
cp build/vitis/app/build/app.elf build/app.elf

cat > build/boot.bif <<BIF
the_ROM_image:
{
    [bootloader] build/fsbl.elf
    build/blink.bit
    build/app.elf
}
BIF
bootgen -arch zynq -image build/boot.bif -w on -o build/BOOT.bin
ls -l build/BOOT.bin

if [ "${1:-}" = "flash" ]; then
    echo "Set JP2 to JTAG, power-cycle the board, then press Enter."
    read -r
    program_flash -f build/BOOT.bin -offset 0 -flash_type qspi-x4-single -fsbl build/fsbl.elf -verify
    echo "Done. Turn the board off, set JP2 to QSPI, turn it on."
fi

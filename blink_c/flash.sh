#!/usr/bin/env bash
# Writes blink_c/build/BOOT.bin to the QSPI flash, replacing what is there.
# Needs JP2 on JTAG and a power cycle first. Run build.sh before this.
set -euo pipefail
cd "$(dirname "$0")/.."
mode=$(xsdb blink_c/read_mode.tcl | tr -d '\r' | awk '/^BOOT_MODE/{print $2}')
[ "$mode" = "0" ] || { echo "Board is not in JTAG mode (got '${mode:-no answer}'). Nothing written."; exit 1; }
program_flash -f blink_c/build/BOOT.bin -offset 0 -flash_type qspi-x4-single \
    -fsbl blink_c/build/fsbl.elf -verify -url tcp:localhost:3121
echo "Done. Turn the board off, set JP2 to QSPI, turn it on."

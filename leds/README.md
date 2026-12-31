# All ten LEDs from C code

`processor -> AXI bus -> AXI GPIO (10 bits) -> LD0..LD9`. Change only `main.c`
for new patterns; the circuit stays the same. Now: LD0 and LD1 take turns, 0.3 s
each, with a "two leds N" message each round.

- In the Vitis window: [docs/quick_guide](../docs/quick_guide/README.md).
- With commands (from the repo root, both settings64.sh files sourced):
  `./leds/build.sh`, `xsdb leds/run_jtag.tcl` (temporary),
  `./leds/flash.sh` (JP2 on JTAG).

Status 2026-12-29: tested with Run in Vitis, then written to QSPI flash with
Vitis > Program Flash and verified. Boot from flash: waiting for the user.

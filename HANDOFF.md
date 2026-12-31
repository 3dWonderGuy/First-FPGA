# Handoff: Blackboard rev D LED blink

## Status (2026-12-29): working
The RealDigital Blackboard rev D (Zynq xc7z007sclg400-1) boots from its QSPI
flash and blinks LD0 without USB programming. Confirmed on the board by the
user; the flash write was verified by reading it back.

## Setup that works
- Linux, Vivado and Vitis 2026.1 on an external drive, which must be plugged in.
- Vivado 2026.1 needs a license file. Details about it stay out of this repository.
- **This repository is public.** Never publish the username, home paths, the computer's
  name, license or network details, serial numbers, or files the programs write by
  themselves. Write `~/fpga`, not the full path. Cover the name in pictures. Start Vivado
  and Vitis from a folder outside this one. `tools/check_private.sh` stops commits with such
  text, but it cannot read pictures: look at each one.
- `xsct` fails here because `xlsclients` is missing, so the Vitis step uses the
  Python API (`blink/vitis_build.py`).

## Commands (from the repo root, after sourcing both settings64.sh files)
- Build everything: `./blink/build.sh` (about 2 minutes; deletes `build/`)
- Temporary load over USB, flash untouched:
  `vivado -mode batch -source blink/program_jtag.tcl`
- Build and write to flash: `./blink/build.sh flash`

## Jumper JP2
- JTAG to write the flash, QSPI to boot from it, SD to boot from a card.
- Power-cycle after moving it. BOOT_MODE register 0xF800025C reads 0 for JTAG
  and 1 for QSPI.

## Original flash contents
The flash held a lab program, `234_lab7_Robot2.elf`, not the factory demo. The
first 16 MB are saved in `flash_backup/` on the user's machine (ignored by git
because this repo is public). Restoring it has not been tested.
RealDigital's rev D self-test files:
https://github.com/RealDigitalOrg/Blackboard/releases/tag/1.0.0-beta

## Second project: blink from C
See `blink_c/README.md` (commands and lessons) and
`docs/gui_guide/` (picture guide for the Vivado and Vitis windows).

## Third project: ten LEDs from C
See `leds/README.md`; short picture guide in `docs/quick_guide/`.

## Example projects 3 to 6 (made in the Vivado and Vitis windows)
Index: `docs/guides.md`. Sources: `examples/`. Working copies, projects and
`BOOT.bin` files: `~/fpga` on the user's machine (Vitis workspace
`~/fpga/guide_demo/vitis_ws`).
- For all four, the flash write was verified by reading back, and the board
  loaded the design from flash when the bootloader was started over JTAG with
  the boot mode forced to QSPI. Power-on with JP2 on QSPI is not yet confirmed
  by the user for these.
- Flash holds the HDMI image `~/fpga/c14_hdmi/BOOT.bin` (written 2026-12-30 from the
  Vitis window, verified; the bootloader loads it from flash over JTAG. The user
  confirmed a real power-on with JP2 on QSPI: the colour bars appear). It replaced `~/fpga/combo5/BOOT.bin`.
- SD card boot works, confirmed by the user on 2026-12-30: 4 GB FAT32 card holding
  `~/fpga/combo5/BOOT.bin`, JP2 on SD.
- A circuit with no program still needs `fsbl.elf` first in the boot image. A
  reusable copy is in `~/fpga/starter_files/fsbl.elf`.
- New Vitis platforms default to `ps7_uart_0`; set stdin and stdout to
  `ps7_uart_1`, or the program hangs at its first message.
- Program Flash can come up with an old or blank image path, blank offset and
  Verify unticked. If it says "Flash type is not specified", pick the type again.

## Website
MkDocs with the Material theme, versions pinned in `requirements-docs.txt`
(the theme gets no new features; its makers' successor is Zensical). Pages are
in `docs/`, settings in `mkdocs.yml`. A push to `main` publishes to
https://3dwonderguy.github.io/First-FPGA/ through `.github/workflows/docs.yml`.
- Preview: `~/.venvs/fpga-docs/bin/mkdocs serve`. Check: `mkdocs build --strict`.
- Pins: edit `tools/pins.csv`, then run `python3 tools/make_pins.py`.
- Say on each page what has and has not been tested on the board.

## C projects
C is the main path; Verilog comes second. `examples/c01_buttons` to `c07_save`
ran on the board (each page in `docs/c/` says what was tested). They use the
ten-LED platform and need no new circuit. The user
confirmed C1 (colour LED, BTN4) and the thumbwheel. Still open: C7 after a real
power-off, and what name is printed next to the colour LED that RealDigital's code calls LD8.
- C7 owns the last 256 KB of the flash (0xFC0000 up). It was empty before.

## Starter circuit (switches, buttons, display, colour LEDs, servos, motion sensor, Pmods)
`examples/starter/`: `draw.tcl` draws it in an open project, `build.tcl` builds it
without the window. Own small Verilog blocks, no RealDigital IP. Built in the
Vivado window (`~/fpga/starter_gui`); Vitis workspace `~/fpga/starter_vitis`
(platform `starter_platform`, apps `c08_switches`, `c09_level`, `c10_colour`; C9 needs library `m` in UserConfig.cmake). Seen from C: switches, motion
sensor IDs 0x68 and 0x3D, gravity. The user confirmed the display, BTN0, C9 (tilt) and
LD10 changing colour (C10). Not yet confirmed: BTN1-3, LD11, exact colour order. Servo pulses (C17), all 23 Pmod pins (C18) and the gyroscope (C19) checked without parts:
the user has no servo or Pmod modules. The user confirmed the gyroscope's quarter turn.
The C part (C1 to C19) is complete. Next: the Verilog part. Guides: `docs/starter/`, `docs/c/08_switches.md`.

## Sound circuit (guide C13)
`examples/sound/add_sound.tcl` adds `sound_level` and `gpio_sound` (0x4125_0000) to a
copy of the starter project. Vivado: `~/fpga/sound_gui`; Vitis: `~/fpga/sound_vitis`
(`sound_platform`, `c13_sound`). Old addresses unchanged. Quiet room reads 24 to 39.
The user confirmed that a clap makes the LEDs jump.

## HDMI circuit (guide C14)
`examples/hdmi/add_hdmi.tcl` adds `hdmi_picture` (640x480, 25 MHz dots) and `gpio_hdmi`
(0x4126_0000 control, +8 status) to a copy of the sound project. Vivado:
`~/fpga/hdmi_gui`; Vitis: `~/fpga/hdmi_vitis` (`hdmi_platform`, `c14_hdmi`). Simulated:
pictures decode correctly and all serial bits match. On the board: 59.5 pictures a
second, status bit 0 = screen plugged in. The user sees the
colour bars on a monitor. and the square
moves with the tilt. Plug detect (P16, status bit 0) reads 1 with the monitor on; it
read 0 once, probably with the monitor unplugged or asleep.

## Files on the SD card (guide C15)
`starter_platform` now has the `xilffs` library. `~/fpga/c15_logger` writes LOGnn.CSV every
5 s (timing checked; user stopped it with BTN0, files read back complete on the laptop). `COUNTS_PER_SECOND` lacks brackets in the 2026.1 library: write
`(COUNTS_PER_SECOND)`. The LM75B's first
read after a pause can return the previous high byte (measured), so C3 and C15 read
twice. Screen helper scripts for the live window: `~/fpga/screen_tools`.

## Music circuit (guide C16)
`examples/tone/add_tone.tcl` adds `tone_player` and `gpio_tone` (0x4127_0000 control: [19:0] pitch,
[27:20] volume; +8 counts waves) to a copy of the HDMI project, so it has everything so far.
Vivado: `~/fpga/music_gui`; Vitis: `~/fpga/music_vitis` (`music_platform`, `c16_music`). Pitches
checked by counting waves on the board. The user confirmed SW5 shows 440.
Not listened to: the user has no headphones. Only the left ear is wired (rev D schematic p.8);
`audio_r` on F16 really goes to Pmod JA1, so remove it if the circuit is ever rebuilt.

## Verilog part (V1 on)
`docs/verilog/`, sources in `examples/v1_switches` and `~/fpga/v1_switches`, Vivado project
`~/fpga/my_switches`. V1 confirmed on the board by the user. Each guide: write, simulate, look at the drawing, build, load. V2 is
`examples/v2_gates`, project `~/fpga/my_gates`, confirmed on the board by the user. V3 is `examples/v3_adder`, project
`~/fpga/my_adder`, confirmed on the board by the user. This part is Verilog only (the user asked to
leave gate drawing out). V4 is `examples/v4_blink`, project `~/fpga/my_blink`,
confirmed on the board by the user. V5 is `examples/v5_button`
(`button.v` is the reusable button block), project `~/fpga/my_button`, careful counter confirmed
on the board by the user. V6 is `examples/v6_display`
(`display.v` is the reusable display block), project `~/fpga/my_display`, confirmed on the
board by the user. V7 is `examples/v7_lock`, project `~/fpga/my_lock`,
confirmed on the board by the user. V8 is `examples/v8_reaction`,
project `~/fpga/my_reaction`, confirmed on the board by the user. The user wants the next guide made
without being asked; only ask if the program worked. V9 is `examples/v9_fade` (`dimmer.v` is the reusable
PWM block), project `~/fpga/my_fade`, confirmed on the board by the user. V10 is `examples/v10_recorder`
(`memory.v` is a block RAM), project `~/fpga/my_recorder`, playback confirmed on the board by the user. The ILA
(Set Up Debug) is refused by the BASIC licence: do not plan guides on it. The USB serial line goes
only to the processor (MIO 48/49), so no pure Verilog text over USB. V11 is `examples/v11_pong`
(`screen.v` is the reusable HDMI block: gives x, y, takes a colour; use its `dot` clock everywhere),
project `~/fpga/my_pong`, confirmed on a monitor by the user. V12 is `examples/v12_photo`
(photo in block RAM, `photo.tcl` makes `photo.mem` from a BMP), project `~/fpga/my_photo`, confirmed
on a monitor by the user. Memories deeper than 32K places fail with DRC REQP-1962 here; make them
wider instead. V13 is `examples/v13_voice` (`microphone.v` and
`speaker.v` are reusable, both for the 25 MHz `dot` clock), project `~/fpga/my_voice`, loaded, not
tried by hand (the user skipped the test, 2026-12-30); never listened to (no headphones). All planned projects are made.
Drawings
of states use ```mermaid blocks (turned on in `mkdocs.yml`).

## Assembly part (A1 on), started 2026-12-30
`docs/assembly/`, sources `examples/a01_add` and `~/fpga/a01_add`, app `a01_add` in the workspace
`~/fpga/starter_vitis` (starter circuit, no Vivado). A1 tested with the debugger: 256 sums, 0 wrong;
switches confirmed by the user. The guides use the Vitis debugger (Debug, Step Over, Register
Inspector). A2 is `a02_count`: 195 checks with the debugger, 0 wrong,
confirmed by the user. A3 is `a03_functions`: 10,000 numbers checked
on the chip, 0 wrong, confirmed by the user. A4 is `a04_race`
(C and assembly in one app): all versions right for 0 to 9999; ticks for 4095: 1261, 127, 46, 53;
buttons confirmed by the user. The series A1 to A4 is complete. Ideas for later: Verilog and C
together (own block next to the processor), a Verilog cheat sheet and a page of reusable blocks.

## Verilog and C together (VC1 on)
`docs/together/`, sources `examples/vc1_race` and `~/fpga/vc1_race`. `add_factory.tcl` adds
`digit_factory` and `gpio_factory` (0x4125_0000) to a copy of the starter project: Vivado
`~/fpga/factory_gui`, Vitis `~/fpga/factory_vitis` (`factory_platform`, `vc1_race`). WNS 0.409.
Measured: C 5319 us, 1 worker 656, 16 workers 42; one AXI GPIO round trip is about 320 processor
ticks. Buttons confirmed by the user.

VC2 is `vc2_flappy`: Flappy Bird. `add_flappy.tcl` adds `flappy_picture` and `gpio_flappy`
(0x4125_0000 orders, +8 answer: F1AB and the picture count) to a copy of the starter project.
Vivado `~/fpga/flappy_gui`, Vitis `~/fpga/flappy_vitis` (`flappy_platform` with xilffs). WNS 2.2.
Robot (SW0 up): 2,496 games on the board; save and read back tested. FLAPPY.TXT on the card.
Works on the user's monitor and by hand. The user found it too complex, so `02a_picture.md`,
`02b_wiring.md` and `02c_game.md` rebuild it in small steps: sources `examples/vc2_steps`
(`circuit/step1..5`, `program/p1..p5`), copy in `~/fpga/vc2_steps`, hand-wired Vivado project
`~/fpga/flappy_wired`. All built or compiled, C steps played on the laptop with a stand-in board;
all ten also run on the board (orders read back), not yet seen on a monitor. Next: a series on drawing circuits with blocks, without Verilog.

## Drawing circuits (D1 on)
`docs/drawing/`. D1 is a full adder from five `ilvector_logic` blocks: `examples/d1_adder`,
`~/fpga/d1_adder`, Vivado `~/fpga/drawn_adder`. Simulated, built, and confirmed by the user. D2 packs it with Create Hierarchy, four copies,
slices and concat: `examples/d2_adder4`, Vivado `~/fpga/drawn_adder4`, 256 sums simulated,
confirmed by the user. D3 is an mm:ss clock from c_counter_binary,
gates and the V6 display: `examples/d3_clock` (`draw_clock.tcl` draws it), Vivado
`~/fpga/drawn_clock`, WNS 5.07, over an hour simulated with pauses, confirmed by the user.
D4 is a light show: C fills a dual-port BRAM (`show_door`, 0x4000_0000), a counter plays it to
the LEDs. `examples/d4_show` (`draw_show.tcl`), Vivado `~/fpga/show_gui`, Vitis
`~/fpga/show_vitis`. Memory read back on the board; confirmed by the user. The drawing
series ends here.

## Look-up pages (2026-12-30)
`docs/reference/`: `blocks.md` (reusable Verilog blocks), `verilog-cheatsheet.md`,
`assembly-cheatsheet.md`, next to the C sheet. The block examples come from
`examples/reference/all_blocks.v`, which was only elaborated in the simulator (needs
`-L unisims_ver -L secureip`), never built for the board. Verilog values checked in xsim,
23 assembly results checked on the processor. A new reusable block belongs in both files.

## Wireless module (ESP32), checked 2026-12-30
`examples/c11_wireless` turns it on (MIO 25 high = normal mode, then MIO 26 high)
and passes text between USB and UART 0 at 115200. It runs Espressif's AT command
software: `AT` gives `OK`, `AT+GMR` gives 1.3.0.0-dev from 2018. Lines end with
CR LF. Default mode is 2 (hotspot), saved in the module. `c11_scanner` (guide C11) sets
mode 1, searches, and restores the old mode. Nothing joined, software unchanged. User confirmed BTN0 and display.
`c12_bluetooth` (guide C12): Bluetooth LE only, the module has no classic Bluetooth
commands. Service A002; write to C304 (C302 returns errors for long messages).
Tested with a raw L2CAP script; through BlueZ the link drops after about 3 s.
The user confirmed it from a phone. When showing scan output, hide the real network names; this repo is public.

## How to write guides (asked for by the user)
Explain why, not only how, and link the matching official RealDigital page
instead of rewriting it. Ask the user to test one thing at a time, loaded first.

## Why the user's first tries failed (March 2026, Windows)
Their processor block had Vivado's default memory settings (32-bit; this board
needs 16-bit) and no UART. Likely cause, read from the files, not reproduced.

## Next
- Keep values after power-off.

## Vivado button by button (software/3a, 3b, 3c)

Detailed tour the user asked for: every button, what for and why. Labels were read by hovering in
Vivado 2026.1. Pictures `docs/software/img/t_*.png`, made from copies of `drawn_clock` and
`my_blink`. Crop out the board's serial number when picturing the Hardware Manager. The Vitis
page is `software/2a-vitis-buttons.md` (pictures `u_*.png`); its Memory Inspector experiment is untried.

## Assembly setup page (assembly/00_setup.md)

The user could not tell which program the assembly guides use. The page now goes from an empty Vitis
to Run, with pictures. **Say in each guide which program and workspace to open.** Assembly files
created later in `src` are not built (`aux_source_directory` skips them); add them in the wizard.
For pictures, start Vitis on `:99` without `DBUS_SESSION_BUS_ADDRESS` and with `GTK_USE_PORTAL=0`,
or Browse opens on the user's own screen. The user said it works (2026-12-31), but
there was no `my_assembly` folder and no board on USB at that time, so treat Run there as unconfirmed.

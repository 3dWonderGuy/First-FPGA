# Run from the repo root: xsdb leds/run_jtag.tcl
# Loads the circuit and the C program over USB. Temporary, flash untouched.
set out [pwd]/leds/build
connect
targets -set -nocase -filter {name =~ "*Cortex-A9*#0*"}
rst -processor
source $out/ps7_init.tcl
ps7_init
targets -set -nocase -filter {name =~ "xc7z007s*"}
fpga -file $out/leds.bit
targets -set -nocase -filter {name =~ "*Cortex-A9*#0*"}
ps7_post_config
dow $out/app.elf
con
after 500
puts [targets]
disconnect
exit

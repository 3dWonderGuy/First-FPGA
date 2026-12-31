# Run from the repo root: vivado -mode batch -source blink/program_jtag.tcl
# Loads build/blink.bit over USB. Temporary: lost at power-off, flash untouched.
open_hw_manager
connect_hw_server
open_hw_target
set dev [lindex [get_hw_devices xc7z007s*] 0]
if {$dev eq ""} { error "xc7z007s not found: check USB cable and board power" }
current_hw_device $dev
set_property PROGRAM.FILE [pwd]/build/blink.bit $dev
program_hw_devices $dev
refresh_hw_device $dev
puts "DONE pin: [get_property REGISTER.CONFIG_STATUS.BIT14_DONE_PIN $dev]"
puts "Boot mode etc:"
report_property $dev REGISTER.CONFIG_STATUS*

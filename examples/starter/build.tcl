# Builds the starter circuit without opening the window:
#   vivado -mode batch -source build.tcl -tclargs <output folder>
set src [file dirname [file normalize [info script]]]
set out [file normalize [lindex $argv 0]]
create_project starter $out/vivado -part xc7z007sclg400-1 -force
add_files [glob $src/*.v]
add_files -fileset constrs_1 $src/pins.xdc
update_compile_order -fileset sources_1
source $src/draw.tcl
launch_runs impl_1 -to_step write_bitstream -jobs 2
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} { error "build failed" }
open_run impl_1
puts "WNS: [get_property SLACK [get_timing_paths -setup]]"
write_hw_platform -fixed -include_bit -force $out/starter.xsa
puts BUILD_OK

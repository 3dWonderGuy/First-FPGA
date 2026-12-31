# Run from the repo root: vivado -mode batch -source blink/vivado.tcl
set root [pwd]
create_project blink $root/build/vivado -part xc7z007sclg400-1 -force
add_files $root/blink/blink.v
add_files -fileset constrs_1 $root/blink/blink.xdc
update_compile_order -fileset sources_1

# Block design: processor (with the Blackboard settings) plus the blink module
create_bd_design system
set ps [create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7 processing_system7_0]
source $root/presets/BlackBoard_revD_ps_presets.tcl
set_property -dict [apply_preset 0] $ps
set_property CONFIG.PCW_USE_M_AXI_GP0 {0} $ps
apply_bd_automation -rule xilinx.com:bd_rule:processing_system7 \
    -config {make_external "FIXED_IO, DDR" Master "Disable" Slave "Disable"} $ps

create_bd_cell -type module -reference blink blink_0
create_bd_port -dir I -type clk -freq_hz 100000000 clk100
create_bd_port -dir O led
connect_bd_net [get_bd_ports clk100] [get_bd_pins blink_0/clk]
connect_bd_net [get_bd_pins blink_0/led] [get_bd_ports led]
validate_bd_design
save_bd_design

set bd [get_files system.bd]
generate_target all $bd
add_files -norecurse [make_wrapper -files $bd -top]
set_property top system_wrapper [current_fileset]
update_compile_order -fileset sources_1

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} { error "build failed" }

file copy -force $root/build/vivado/blink.runs/impl_1/system_wrapper.bit $root/build/blink.bit
write_hw_platform -fixed -include_bit -force $root/build/system.xsa

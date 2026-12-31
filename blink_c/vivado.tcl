# Run from the repo root: vivado -mode batch -source blink_c/vivado.tcl
# Hardware: processor --AXI bus--> AXI GPIO --> LD0. No blink logic here.
set root [pwd]
set out $root/blink_c/build
create_project blink_c $out/vivado -part xc7z007sclg400-1 -force
add_files -fileset constrs_1 $root/blink_c/pins.xdc

create_bd_design system
set ps [create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7 processing_system7_0]
source $root/presets/BlackBoard_revD_ps_presets.tcl
set_property -dict [apply_preset 0] $ps
set_property CONFIG.PCW_USE_M_AXI_GP0 {1} $ps
apply_bd_automation -rule xilinx.com:bd_rule:processing_system7 \
    -config {make_external "FIXED_IO, DDR" Master "Disable" Slave "Disable"} $ps

set gpio [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio axi_gpio_0]
set_property -dict {CONFIG.C_GPIO_WIDTH 1 CONFIG.C_ALL_OUTPUTS 1} $gpio
apply_bd_automation -rule xilinx.com:bd_rule:axi4 \
    -config {Master "/processing_system7_0/M_AXI_GP0" Clk "Auto"} [get_bd_intf_pins axi_gpio_0/S_AXI]
create_bd_port -dir O -from 0 -to 0 led
connect_bd_net [get_bd_pins axi_gpio_0/gpio_io_o] [get_bd_ports led]
assign_bd_address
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
open_run impl_1
puts "WNS: [get_property SLACK [get_timing_paths -setup]]"
file copy -force $out/vivado/blink_c.runs/impl_1/system_wrapper.bit $out/blink_c.bit
write_hw_platform -fixed -include_bit -force $out/system.xsa

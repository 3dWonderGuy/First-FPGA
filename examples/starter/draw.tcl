# Draws the starter circuit in the project that is open now.
# In Vivado: New Project (part xc7z007sclg400-1), add the .v files and pins.xdc,
# then type in the Tcl Console:   source <this folder>/draw.tcl
set here [file dirname [file normalize [info script]]]
set preset $here/BlackBoard_revD_ps_presets.tcl
if {![file exists $preset]} {set preset $here/../../presets/BlackBoard_revD_ps_presets.tcl}
create_bd_design system
set ps [create_bd_cell -type ip -vlnv xilinx.com:ip:processing_system7 ps]
source $preset
set_property -dict [apply_preset 0] $ps
set_property -dict {CONFIG.PCW_USE_M_AXI_GP0 1 CONFIG.PCW_SPI0_PERIPHERAL_ENABLE 1 CONFIG.PCW_SPI0_SPI0_IO EMIO
  CONFIG.PCW_GPIO_EMIO_GPIO_ENABLE 1 CONFIG.PCW_GPIO_EMIO_GPIO_IO 23
  CONFIG.PCW_USE_FABRIC_INTERRUPT 1 CONFIG.PCW_IRQ_F2P_INTR 1} $ps
apply_bd_automation -rule xilinx.com:bd_rule:processing_system7 -config {make_external "FIXED_IO, DDR" Master "Disable" Slave "Disable"} $ps
proc gpio {name props} {
  set g [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio $name]
  set_property -dict $props $g
  apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/ps/M_AXI_GP0" Clk "Auto"} [get_bd_intf_pins $name/S_AXI]
}
gpio gpio_led {CONFIG.C_GPIO_WIDTH 10 CONFIG.C_ALL_OUTPUTS 1}
gpio gpio_in {CONFIG.C_GPIO_WIDTH 12 CONFIG.C_ALL_INPUTS 1 CONFIG.C_IS_DUAL 1 CONFIG.C_GPIO2_WIDTH 4 CONFIG.C_ALL_INPUTS_2 1 CONFIG.C_INTERRUPT_PRESENT 1}
gpio gpio_seg {CONFIG.C_GPIO_WIDTH 32 CONFIG.C_ALL_OUTPUTS 1}
gpio gpio_rgb {CONFIG.C_GPIO_WIDTH 32 CONFIG.C_ALL_OUTPUTS 1 CONFIG.C_IS_DUAL 1 CONFIG.C_GPIO2_WIDTH 32 CONFIG.C_ALL_OUTPUTS_2 1}
gpio gpio_servo {CONFIG.C_GPIO_WIDTH 32 CONFIG.C_ALL_OUTPUTS 1 CONFIG.C_IS_DUAL 1 CONFIG.C_GPIO2_WIDTH 32 CONFIG.C_ALL_OUTPUTS_2 1}
foreach m {seven_seg rgb_pwm servo_pwm imu_join} { create_bd_cell -type module -reference $m $m }
proc out {name pin {w 0}} {
  if {$w} {create_bd_port -dir O -from [expr $w-1] -to 0 $name} else {create_bd_port -dir O $name}
  connect_bd_net [get_bd_pins $pin] [get_bd_ports $name] }
proc wire {args} { connect_bd_net [get_bd_pins $args] }
wire ps/FCLK_CLK0 seven_seg/clk rgb_pwm/clk servo_pwm/clk
wire gpio_seg/gpio_io_o seven_seg/value
wire gpio_rgb/gpio_io_o rgb_pwm/colour_a
wire gpio_rgb/gpio2_io_o rgb_pwm/colour_b
wire gpio_servo/gpio_io_o servo_pwm/width_a
wire gpio_servo/gpio2_io_o servo_pwm/width_b
wire gpio_in/ip2intc_irpt ps/IRQ_F2P
out led gpio_led/gpio_io_o 10
out seg_an seven_seg/seg_an 4
out seg seven_seg/seg 7
out seg_dp seven_seg/seg_dp
out ld10 rgb_pwm/ld10 3
out ld11 rgb_pwm/ld11 3
out servo servo_pwm/servo 4
create_bd_port -dir I -from 11 -to 0 sw; connect_bd_net [get_bd_ports sw] [get_bd_pins gpio_in/gpio_io_i]
create_bd_port -dir I -from 3 -to 0 btn; connect_bd_net [get_bd_ports btn] [get_bd_pins gpio_in/gpio2_io_i]
# Motion sensor
out imu_sclk ps/SPI0_SCLK_O
out imu_mosi ps/SPI0_MOSI_O
out imu_cs_ag ps/SPI0_SS_O
out imu_cs_m ps/SPI0_SS1_O
wire ps/SPI0_SS_O imu_join/ss_ag
foreach p {sdo_ag sdo_m} { create_bd_port -dir I imu_$p; connect_bd_net [get_bd_ports imu_$p] [get_bd_pins imu_join/$p] }
wire imu_join/miso ps/SPI0_MISO_I
set one [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant one]
wire one/dout ps/SPI0_SS_I
set zero [create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant zero]; set_property CONFIG.CONST_VAL 0 $zero
wire zero/dout ps/SPI0_SCLK_I ps/SPI0_MOSI_I
out imu_den zero/dout
# Pmods
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 pmod
connect_bd_intf_net [get_bd_intf_pins ps/GPIO_0] [get_bd_intf_ports pmod]
assign_bd_address
validate_bd_design
save_bd_design
set bd [get_files system.bd]
set_property synth_checkpoint_mode None $bd
generate_target all $bd
add_files -norecurse [make_wrapper -files $bd -top]
set_property top system_wrapper [current_fileset]
update_compile_order -fileset sources_1
regenerate_bd_layout
puts "Starter circuit drawn"

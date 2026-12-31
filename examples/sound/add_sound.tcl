# Adds the microphone to a copy of the starter circuit.
# In Vivado: open the starter project, File > Project > Save As, then type:
#   source <this folder>/add_sound.tcl
set here [file dirname [file normalize [info script]]]
add_files $here/sound_level.v
add_files -fileset constrs_1 $here/pins_sound.xdc
update_compile_order -fileset sources_1
open_bd_design [get_files system.bd]

create_bd_cell -type module -reference sound_level sound_level
set g [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio gpio_sound]
set_property -dict {CONFIG.C_GPIO_WIDTH 32 CONFIG.C_ALL_INPUTS 1} $g
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/ps/M_AXI_GP0" Clk "Auto"} [get_bd_intf_pins gpio_sound/S_AXI]

connect_bd_net [get_bd_pins ps/FCLK_CLK0] [get_bd_pins sound_level/clk]
connect_bd_net [get_bd_pins sound_level/result] [get_bd_pins gpio_sound/gpio_io_i]
create_bd_port -dir O mic_clk
create_bd_port -dir I mic_data
connect_bd_net [get_bd_pins sound_level/mic_clk] [get_bd_ports mic_clk]
connect_bd_net [get_bd_pins sound_level/mic_data] [get_bd_ports mic_data]
assign_bd_address
validate_bd_design
regenerate_bd_layout
save_bd_design
generate_target all [get_files system.bd]
puts "Microphone added"

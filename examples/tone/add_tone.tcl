# Adds the headphone output to a copy of the starter circuit
# (with or without the microphone and HDMI).
# In Vivado: open the project, File > Project > Save As, then type:
#   source <this folder>/add_tone.tcl
set here [file dirname [file normalize [info script]]]
add_files $here/tone_player.v
add_files -fileset constrs_1 $here/pins_tone.xdc
update_compile_order -fileset sources_1
open_bd_design [get_files system.bd]

create_bd_cell -type module -reference tone_player tone_player
set g [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio gpio_tone]
set_property -dict {CONFIG.C_GPIO_WIDTH 32 CONFIG.C_ALL_OUTPUTS 1 CONFIG.C_IS_DUAL 1
                    CONFIG.C_GPIO2_WIDTH 32 CONFIG.C_ALL_INPUTS_2 1} $g
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/ps/M_AXI_GP0" Clk "Auto"} [get_bd_intf_pins gpio_tone/S_AXI]

connect_bd_net [get_bd_pins ps/FCLK_CLK0] [get_bd_pins tone_player/clk]
connect_bd_net [get_bd_pins gpio_tone/gpio_io_o] [get_bd_pins tone_player/control]
connect_bd_net [get_bd_pins tone_player/status] [get_bd_pins gpio_tone/gpio2_io_i]
foreach p {audio_l audio_r} {
    create_bd_port -dir O $p
    connect_bd_net [get_bd_pins tone_player/$p] [get_bd_ports $p]
}
assign_bd_address
validate_bd_design
regenerate_bd_layout
save_bd_design
generate_target all [get_files system.bd]
puts "Headphone output added"

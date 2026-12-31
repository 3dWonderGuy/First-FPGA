# Adds an HDMI picture to a copy of the starter circuit (with or without the microphone).
# In Vivado: open the project, File > Project > Save As, then type:
#   source <this folder>/add_hdmi.tcl
set here [file dirname [file normalize [info script]]]
add_files [glob $here/*.v]
add_files -fileset constrs_1 $here/pins_hdmi.xdc
update_compile_order -fileset sources_1
open_bd_design [get_files system.bd]

create_bd_cell -type module -reference hdmi_picture hdmi_picture
set g [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio gpio_hdmi]
set_property -dict {CONFIG.C_GPIO_WIDTH 32 CONFIG.C_ALL_OUTPUTS 1 CONFIG.C_IS_DUAL 1
                    CONFIG.C_GPIO2_WIDTH 32 CONFIG.C_ALL_INPUTS_2 1} $g
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/ps/M_AXI_GP0" Clk "Auto"} [get_bd_intf_pins gpio_hdmi/S_AXI]

connect_bd_net [get_bd_pins ps/FCLK_CLK0] [get_bd_pins hdmi_picture/clk]
connect_bd_net [get_bd_pins gpio_hdmi/gpio_io_o] [get_bd_pins hdmi_picture/control]
connect_bd_net [get_bd_pins hdmi_picture/status] [get_bd_pins gpio_hdmi/gpio2_io_i]
create_bd_port -dir I hdmi_hpd
create_bd_port -dir O hdmi_clk_p
create_bd_port -dir O hdmi_clk_n
create_bd_port -dir O -from 2 -to 0 hdmi_d_p
create_bd_port -dir O -from 2 -to 0 hdmi_d_n
foreach p {hdmi_hpd hdmi_clk_p hdmi_clk_n hdmi_d_p hdmi_d_n} {
    connect_bd_net [get_bd_pins hdmi_picture/$p] [get_bd_ports $p]
}
assign_bd_address
validate_bd_design
regenerate_bd_layout
save_bd_design
generate_target all [get_files system.bd]
puts "HDMI added"

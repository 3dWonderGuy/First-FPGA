# Adds the digit factory to a copy of the starter circuit.
# In Vivado: open the starter project, File > Project > Save As, then type:
#   source <this folder>/add_factory.tcl
set here [file dirname [file normalize [info script]]]
add_files [list $here/digits.v $here/digit_factory.v]
update_compile_order -fileset sources_1
open_bd_design [get_files system.bd]

create_bd_cell -type module -reference digit_factory digit_factory
set g [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio gpio_factory]
set_property -dict {CONFIG.C_GPIO_WIDTH 32 CONFIG.C_ALL_OUTPUTS 1 CONFIG.C_IS_DUAL 1
                    CONFIG.C_GPIO2_WIDTH 32 CONFIG.C_ALL_INPUTS_2 1} $g
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/ps/M_AXI_GP0" Clk "Auto"} [get_bd_intf_pins gpio_factory/S_AXI]

connect_bd_net [get_bd_pins ps/FCLK_CLK0] [get_bd_pins digit_factory/clk]
connect_bd_net [get_bd_pins gpio_factory/gpio_io_o] [get_bd_pins digit_factory/control]
connect_bd_net [get_bd_pins digit_factory/answer] [get_bd_pins gpio_factory/gpio2_io_i]
assign_bd_address
validate_bd_design
regenerate_bd_layout
save_bd_design
generate_target all [get_files system.bd]
puts "Digit factory added at [get_property OFFSET [get_bd_addr_segs -of_objects [get_bd_addr_spaces ps/Data] -filter {NAME =~ *gpio_factory*}]]"

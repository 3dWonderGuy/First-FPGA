# Adds the light show of D4 to a copy of the starter circuit. In Vivado: open the starter
# project, File > Project > Save As, then type:   source <this folder>/draw_show.tcl
open_bd_design [get_files system.bd]

# A memory with two doors. The processor uses door A
set c [create_bd_cell -type ip -vlnv xilinx.com:ip:axi_bram_ctrl show_door]
set_property CONFIG.SINGLE_PORT_BRAM 1 $c
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config {Master "/ps/M_AXI_GP0" Clk "Auto"} [get_bd_intf_pins show_door/S_AXI]
set m [create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen show_memory]
set_property CONFIG.Memory_Type True_Dual_Port_RAM $m
connect_bd_intf_net [get_bd_intf_pins show_door/BRAM_PORTA] [get_bd_intf_pins show_memory/BRAM_PORTA]

# The player: a counter. Its top six bits say which of the 64 pictures is next
set c [create_bd_cell -type ip -vlnv xilinx.com:ip:c_counter_binary player]
set_property CONFIG.Output_Width 29 $c
connect_bd_net [get_bd_pins ps/FCLK_CLK0] [get_bd_pins player/CLK] [get_bd_pins show_memory/clkb]
set c [create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilslice:1.0 step]
set_property -dict {CONFIG.DIN_WIDTH 29 CONFIG.DIN_FROM 28 CONFIG.DIN_TO 23} $c
connect_bd_net [get_bd_pins player/Q] [get_bd_pins step/Din]

# The address counts bytes, and each picture has 4 bytes: so two zeros below the step
foreach {n w v} {zero_2 2 0 zero_24 24 0 zero_4 4 0 zero_32 32 0 yes 1 1 no 1 0} {
    set c [create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconstant:1.0 $n]
    set_property -dict [list CONFIG.CONST_WIDTH $w CONFIG.CONST_VAL $v] $c
}
set c [create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconcat:1.0 address]
set_property -dict {CONFIG.NUM_PORTS 3 CONFIG.IN0_WIDTH 2 CONFIG.IN1_WIDTH 6 CONFIG.IN2_WIDTH 24} $c
connect_bd_net [get_bd_pins zero_2/dout]  [get_bd_pins address/In0]
connect_bd_net [get_bd_pins step/Dout]    [get_bd_pins address/In1]
connect_bd_net [get_bd_pins zero_24/dout] [get_bd_pins address/In2]

# Door B: always open, only for reading
connect_bd_net [get_bd_pins address/dout] [get_bd_pins show_memory/addrb]
connect_bd_net [get_bd_pins yes/dout]      [get_bd_pins show_memory/enb]
connect_bd_net [get_bd_pins no/dout]     [get_bd_pins show_memory/rstb]
connect_bd_net [get_bd_pins zero_4/dout]  [get_bd_pins show_memory/web]
connect_bd_net [get_bd_pins zero_32/dout] [get_bd_pins show_memory/dinb]

# The lowest ten bits go to the lights, instead of the wire from gpio_led
set c [create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilslice:1.0 lights]
set_property -dict {CONFIG.DIN_WIDTH 32 CONFIG.DIN_FROM 9 CONFIG.DIN_TO 0} $c
connect_bd_net [get_bd_pins show_memory/doutb] [get_bd_pins lights/Din]
delete_bd_objs [get_bd_nets -of_objects [get_bd_ports led]]
connect_bd_net [get_bd_pins lights/Dout] [get_bd_ports led]

assign_bd_address
regenerate_bd_layout
validate_bd_design
save_bd_design
set s [get_bd_addr_segs -of_objects [get_bd_addr_spaces ps/Data] -filter {NAME =~ *show_door*}]
puts "Show memory at [get_property OFFSET $s], [get_property RANGE $s]"

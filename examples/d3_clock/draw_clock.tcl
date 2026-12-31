# Draws the clock of D3 in an open, empty block design. In Vivado:
#   source <this folder>/draw_clock.tcl
# Set 'second' before, to make the seconds shorter for a simulation.
if {![info exists second]} { set second 100000000 }

proc counter {name bits last} {
    set c [create_bd_cell -type ip -vlnv xilinx.com:ip:c_counter_binary $name]
    set_property -dict [list CONFIG.Output_Width $bits CONFIG.Restrict_Count true \
        CONFIG.Final_Count_Value [format %X $last] CONFIG.CE true CONFIG.SCLR true \
        CONFIG.Sync_Threshold_Output true CONFIG.Threshold_Value [format %X $last]] $c
    connect_bd_net [get_bd_ports clk]   [get_bd_pins $name/CLK]
    connect_bd_net [get_bd_ports reset] [get_bd_pins $name/SCLR]
}
proc gate {name kind} {
    set c [create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilvector_logic:1.0 $name]
    set_property -dict [list CONFIG.C_SIZE 1 CONFIG.C_OPERATION $kind] $c
}
proc wire {from args} { foreach to $args { connect_bd_net [get_bd_pins $from] [get_bd_pins $to] } }

create_bd_port -dir I -type clk -freq_hz 100000000 clk
create_bd_port -dir I reset
create_bd_port -dir I pause
create_bd_port -dir O -from 3 -to 0 an
create_bd_port -dir O -from 6 -to 0 seg
create_bd_port -dir O dp

counter one_second 27 [expr {$second - 1}]
counter sec_1  4 9
counter sec_10 4 5
counter min_1  4 9
counter min_10 4 5

gate run not
foreach g {go_1 go_2 go_3 go_4} { gate $g and }
connect_bd_net [get_bd_ports pause] [get_bd_pins run/Op1]
wire run/Res            one_second/CE go_1/Op1
wire one_second/THRESH0 go_1/Op2
wire go_1/Res           sec_1/CE  go_2/Op1
wire sec_1/THRESH0      go_2/Op2
wire go_2/Res           sec_10/CE go_3/Op1
wire sec_10/THRESH0     go_3/Op2
wire go_3/Res           min_1/CE  go_4/Op1
wire min_1/THRESH0      go_4/Op2
wire go_4/Res           min_10/CE

set c [create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconcat:1.0 digits]
set_property CONFIG.NUM_PORTS 4 $c
wire sec_1/Q digits/In0
wire sec_10/Q digits/In1
wire min_1/Q digits/In2
wire min_10/Q digits/In3

create_bd_cell -type module -reference display display
connect_bd_net [get_bd_ports clk] [get_bd_pins display/clk]
wire digits/dout display/digits
connect_bd_net [get_bd_pins display/an]  [get_bd_ports an]
connect_bd_net [get_bd_pins display/seg] [get_bd_ports seg]
create_bd_cell -type inline_hdl -vlnv xilinx.com:inline_hdl:ilconstant:1.0 one
connect_bd_net [get_bd_pins one/dout] [get_bd_ports dp]

regenerate_bd_layout
validate_bd_design
save_bd_design

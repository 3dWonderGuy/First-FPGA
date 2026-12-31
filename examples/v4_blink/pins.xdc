# The 100 MHz clock and five lights. Blackboard rev D
set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports {clk}]
create_clock -period 10.000 -name clk [get_ports clk]      ;# one tick every 10 ns

set_property -dict {PACKAGE_PIN N20 IOSTANDARD LVCMOS33} [get_ports {slow}]
set_property -dict {PACKAGE_PIN P20 IOSTANDARD LVCMOS33} [get_ports {fast[0]}]
set_property -dict {PACKAGE_PIN R19 IOSTANDARD LVCMOS33} [get_ports {fast[1]}]
set_property -dict {PACKAGE_PIN T20 IOSTANDARD LVCMOS33} [get_ports {fast[2]}]
set_property -dict {PACKAGE_PIN T19 IOSTANDARD LVCMOS33} [get_ports {fast[3]}]

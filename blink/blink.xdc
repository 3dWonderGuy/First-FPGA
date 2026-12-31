# Pins from RealDigital's rev D files
set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports clk100]
create_clock -period 10.000 -name clk100 [get_ports clk100]
set_property -dict {PACKAGE_PIN N20 IOSTANDARD LVCMOS33} [get_ports led]

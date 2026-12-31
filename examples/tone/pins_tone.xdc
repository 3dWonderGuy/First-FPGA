# Headphone output, Blackboard rev D. The right side shares F16 with Pmod JA pin 1.
set_property -dict {PACKAGE_PIN G18 IOSTANDARD LVCMOS33} [get_ports audio_l]
set_property -dict {PACKAGE_PIN F16 IOSTANDARD LVCMOS33} [get_ports audio_r]

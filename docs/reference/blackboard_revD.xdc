## Blackboard rev D, every FPGA pin.
## Remove the # from the lines you need. The name in get_ports must
## match the port name in your design.

#set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports {clk}]  ;# Clock, 100 MHz
#set_property -dict {PACKAGE_PIN F17 IOSTANDARD LVCMOS33} [get_ports {ja1n}]  ;# Pmod JA1N
#set_property -dict {PACKAGE_PIN G19 IOSTANDARD LVCMOS33} [get_ports {ja2p}]  ;# Pmod JA2P
#set_property -dict {PACKAGE_PIN G20 IOSTANDARD LVCMOS33} [get_ports {ja2n}]  ;# Pmod JA2N
#set_property -dict {PACKAGE_PIN E18 IOSTANDARD LVCMOS33} [get_ports {ja3p}]  ;# Pmod JA3P
#set_property -dict {PACKAGE_PIN E19 IOSTANDARD LVCMOS33} [get_ports {ja3n}]  ;# Pmod JA3N
#set_property -dict {PACKAGE_PIN E17 IOSTANDARD LVCMOS33} [get_ports {ja4p}]  ;# Pmod JA4P
#set_property -dict {PACKAGE_PIN D18 IOSTANDARD LVCMOS33} [get_ports {ja4n}]  ;# Pmod JA4N
#set_property -dict {PACKAGE_PIN D19 IOSTANDARD LVCMOS33} [get_ports {jb1p}]  ;# Pmod JB1P
#set_property -dict {PACKAGE_PIN D20 IOSTANDARD LVCMOS33} [get_ports {jb1n}]  ;# Pmod JB1N
#set_property -dict {PACKAGE_PIN F19 IOSTANDARD LVCMOS33} [get_ports {jb2p}]  ;# Pmod JB2P
#set_property -dict {PACKAGE_PIN F20 IOSTANDARD LVCMOS33} [get_ports {jb2n}]  ;# Pmod JB2N
#set_property -dict {PACKAGE_PIN C20 IOSTANDARD LVCMOS33} [get_ports {jb3p}]  ;# Pmod JB3P
#set_property -dict {PACKAGE_PIN B20 IOSTANDARD LVCMOS33} [get_ports {jb3n}]  ;# Pmod JB3N
#set_property -dict {PACKAGE_PIN B19 IOSTANDARD LVCMOS33} [get_ports {jb4p}]  ;# Pmod JB4P
#set_property -dict {PACKAGE_PIN A20 IOSTANDARD LVCMOS33} [get_ports {jb4n}]  ;# Pmod JB4N
#set_property -dict {PACKAGE_PIN V15 IOSTANDARD LVCMOS33} [get_ports {jc1}]  ;# Pmod JC1
#set_property -dict {PACKAGE_PIN W15 IOSTANDARD LVCMOS33} [get_ports {jc2}]  ;# Pmod JC2
#set_property -dict {PACKAGE_PIN V16 IOSTANDARD LVCMOS33} [get_ports {jc3}]  ;# Pmod JC3
#set_property -dict {PACKAGE_PIN T16 IOSTANDARD LVCMOS33} [get_ports {jc4}]  ;# Pmod JC4
#set_property -dict {PACKAGE_PIN M19 IOSTANDARD LVCMOS33} [get_ports {jc7}]  ;# Pmod JC7
#set_property -dict {PACKAGE_PIN G14 IOSTANDARD LVCMOS33} [get_ports {jc8}]  ;# Pmod JC8
#set_property -dict {PACKAGE_PIN G17 IOSTANDARD LVCMOS33} [get_ports {jc9}]  ;# Pmod JC9
#set_property -dict {PACKAGE_PIN G15 IOSTANDARD LVCMOS33} [get_ports {jc10}]  ;# Pmod JC10
#set_property -dict {PACKAGE_PIN H20 IOSTANDARD LVCMOS33} [get_ports {gyro_spc}]  ;# Motion sensor: clock
#set_property -dict {PACKAGE_PIN J19 IOSTANDARD LVCMOS33} [get_ports {gyro_sdi}]  ;# Motion sensor: data to sensor
#set_property -dict {PACKAGE_PIN J20 IOSTANDARD LVCMOS33} [get_ports {gyro_sdo_ag}]  ;# Motion sensor: data from accelerometer and gyroscope
#set_property -dict {PACKAGE_PIN L17 IOSTANDARD LVCMOS33} [get_ports {gyro_sdo_m}]  ;# Motion sensor: data from magnetometer
#set_property -dict {PACKAGE_PIN K17 IOSTANDARD LVCMOS33} [get_ports {gyro_ss_ag}]  ;# Motion sensor: select accelerometer and gyroscope
#set_property -dict {PACKAGE_PIN K16 IOSTANDARD LVCMOS33} [get_ports {gyro_ss_m}]  ;# Motion sensor: select magnetometer
#set_property -dict {PACKAGE_PIN L20 IOSTANDARD LVCMOS33} [get_ports {gyro_drdy_m}]  ;# Motion sensor: magnetometer data ready
#set_property -dict {PACKAGE_PIN M20 IOSTANDARD LVCMOS33} [get_ports {gyro_int1_ag}]  ;# Motion sensor: accelerometer and gyroscope interrupt
#set_property -dict {PACKAGE_PIN L19 IOSTANDARD LVCMOS33} [get_ports {gyro_int_m}]  ;# Motion sensor: magnetometer interrupt
#set_property -dict {PACKAGE_PIN J14 IOSTANDARD LVCMOS33} [get_ports {imu_den}]  ;# Motion sensor: data enable
#set_property -dict {PACKAGE_PIN G18 IOSTANDARD LVCMOS33} [get_ports {audio_l}]  ;# Audio out left
#set_property -dict {PACKAGE_PIN F16 IOSTANDARD LVCMOS33} [get_ports {audio_r}]  ;# Audio out right
#set_property -dict {PACKAGE_PIN L14 IOSTANDARD LVCMOS33} [get_ports {mic_data}]  ;# Microphone data
#set_property -dict {PACKAGE_PIN N15 IOSTANDARD LVCMOS33} [get_ports {mic_clk}]  ;# Microphone clock
#set_property -dict {PACKAGE_PIN U14 IOSTANDARD LVCMOS33} [get_ports {esp_rxd}]  ;# Wi-Fi module serial link 2, receive
#set_property -dict {PACKAGE_PIN U15 IOSTANDARD LVCMOS33} [get_ports {esp_txd}]  ;# Wi-Fi module serial link 2, send
#set_property -dict {PACKAGE_PIN R17 IOSTANDARD LVCMOS33} [get_ports {sw[0]}]  ;# Switch SW0
#set_property -dict {PACKAGE_PIN U20 IOSTANDARD LVCMOS33} [get_ports {sw[1]}]  ;# Switch SW1
#set_property -dict {PACKAGE_PIN R16 IOSTANDARD LVCMOS33} [get_ports {sw[2]}]  ;# Switch SW2
#set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} [get_ports {sw[3]}]  ;# Switch SW3
#set_property -dict {PACKAGE_PIN R14 IOSTANDARD LVCMOS33} [get_ports {sw[4]}]  ;# Switch SW4
#set_property -dict {PACKAGE_PIN P14 IOSTANDARD LVCMOS33} [get_ports {sw[5]}]  ;# Switch SW5
#set_property -dict {PACKAGE_PIN L15 IOSTANDARD LVCMOS33} [get_ports {sw[6]}]  ;# Switch SW6
#set_property -dict {PACKAGE_PIN M15 IOSTANDARD LVCMOS33} [get_ports {sw[7]}]  ;# Switch SW7
#set_property -dict {PACKAGE_PIN T10 IOSTANDARD LVCMOS33} [get_ports {sw[8]}]  ;# Switch SW8
#set_property -dict {PACKAGE_PIN T12 IOSTANDARD LVCMOS33} [get_ports {sw[9]}]  ;# Switch SW9
#set_property -dict {PACKAGE_PIN T11 IOSTANDARD LVCMOS33} [get_ports {sw[10]}]  ;# Switch SW10
#set_property -dict {PACKAGE_PIN T14 IOSTANDARD LVCMOS33} [get_ports {sw[11]}]  ;# Switch SW11
#set_property -dict {PACKAGE_PIN W14 IOSTANDARD LVCMOS33} [get_ports {btn[0]}]  ;# Button BTN0
#set_property -dict {PACKAGE_PIN W13 IOSTANDARD LVCMOS33} [get_ports {btn[1]}]  ;# Button BTN1
#set_property -dict {PACKAGE_PIN P15 IOSTANDARD LVCMOS33} [get_ports {btn[2]}]  ;# Button BTN2
#set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33} [get_ports {btn[3]}]  ;# Button BTN3
#set_property -dict {PACKAGE_PIN N20 IOSTANDARD LVCMOS33} [get_ports {led[0]}]  ;# LED LD0
#set_property -dict {PACKAGE_PIN P20 IOSTANDARD LVCMOS33} [get_ports {led[1]}]  ;# LED LD1
#set_property -dict {PACKAGE_PIN R19 IOSTANDARD LVCMOS33} [get_ports {led[2]}]  ;# LED LD2
#set_property -dict {PACKAGE_PIN T20 IOSTANDARD LVCMOS33} [get_ports {led[3]}]  ;# LED LD3
#set_property -dict {PACKAGE_PIN T19 IOSTANDARD LVCMOS33} [get_ports {led[4]}]  ;# LED LD4
#set_property -dict {PACKAGE_PIN U13 IOSTANDARD LVCMOS33} [get_ports {led[5]}]  ;# LED LD5
#set_property -dict {PACKAGE_PIN V20 IOSTANDARD LVCMOS33} [get_ports {led[6]}]  ;# LED LD6
#set_property -dict {PACKAGE_PIN W20 IOSTANDARD LVCMOS33} [get_ports {led[7]}]  ;# LED LD7
#set_property -dict {PACKAGE_PIN W19 IOSTANDARD LVCMOS33} [get_ports {led[8]}]  ;# LED LD8
#set_property -dict {PACKAGE_PIN Y19 IOSTANDARD LVCMOS33} [get_ports {led[9]}]  ;# LED LD9
#set_property -dict {PACKAGE_PIN Y14 IOSTANDARD LVCMOS33} [get_ports {ld11_r}]  ;# Colour LED LD11 red
#set_property -dict {PACKAGE_PIN Y16 IOSTANDARD LVCMOS33} [get_ports {ld11_g}]  ;# Colour LED LD11 green
#set_property -dict {PACKAGE_PIN Y17 IOSTANDARD LVCMOS33} [get_ports {ld11_b}]  ;# Colour LED LD11 blue
#set_property -dict {PACKAGE_PIN W18 IOSTANDARD LVCMOS33} [get_ports {ld10_r}]  ;# Colour LED LD10 red
#set_property -dict {PACKAGE_PIN W16 IOSTANDARD LVCMOS33} [get_ports {ld10_g}]  ;# Colour LED LD10 green
#set_property -dict {PACKAGE_PIN Y18 IOSTANDARD LVCMOS33} [get_ports {ld10_b}]  ;# Colour LED LD10 blue
#set_property -dict {PACKAGE_PIN K19 IOSTANDARD LVCMOS33} [get_ports {seg_an[0]}]  ;# Display digit 0
#set_property -dict {PACKAGE_PIN H17 IOSTANDARD LVCMOS33} [get_ports {seg_an[1]}]  ;# Display digit 1
#set_property -dict {PACKAGE_PIN M18 IOSTANDARD LVCMOS33} [get_ports {seg_an[2]}]  ;# Display digit 2
#set_property -dict {PACKAGE_PIN L16 IOSTANDARD LVCMOS33} [get_ports {seg_an[3]}]  ;# Display digit 3
#set_property -dict {PACKAGE_PIN K14 IOSTANDARD LVCMOS33} [get_ports {seg[0]}]  ;# Display segment A
#set_property -dict {PACKAGE_PIN H15 IOSTANDARD LVCMOS33} [get_ports {seg[1]}]  ;# Display segment B
#set_property -dict {PACKAGE_PIN J18 IOSTANDARD LVCMOS33} [get_ports {seg[2]}]  ;# Display segment C
#set_property -dict {PACKAGE_PIN J15 IOSTANDARD LVCMOS33} [get_ports {seg[3]}]  ;# Display segment D
#set_property -dict {PACKAGE_PIN M17 IOSTANDARD LVCMOS33} [get_ports {seg[4]}]  ;# Display segment E
#set_property -dict {PACKAGE_PIN J16 IOSTANDARD LVCMOS33} [get_ports {seg[5]}]  ;# Display segment F
#set_property -dict {PACKAGE_PIN H18 IOSTANDARD LVCMOS33} [get_ports {seg[6]}]  ;# Display segment G
#set_property -dict {PACKAGE_PIN K18 IOSTANDARD LVCMOS33} [get_ports {seg_dp}]  ;# Display decimal point
#set_property -dict {PACKAGE_PIN U19 IOSTANDARD TMDS_33} [get_ports {hdmi_clk_n}]  ;# HDMI clock -
#set_property -dict {PACKAGE_PIN U18 IOSTANDARD TMDS_33} [get_ports {hdmi_clk_p}]  ;# HDMI clock +
#set_property -dict {PACKAGE_PIN V18 IOSTANDARD TMDS_33} [get_ports {hdmi_d_n[0]}]  ;# HDMI data 0 -
#set_property -dict {PACKAGE_PIN V17 IOSTANDARD TMDS_33} [get_ports {hdmi_d_p[0]}]  ;# HDMI data 0 +
#set_property -dict {PACKAGE_PIN P18 IOSTANDARD TMDS_33} [get_ports {hdmi_d_n[1]}]  ;# HDMI data 1 -
#set_property -dict {PACKAGE_PIN N17 IOSTANDARD TMDS_33} [get_ports {hdmi_d_p[1]}]  ;# HDMI data 1 +
#set_property -dict {PACKAGE_PIN P19 IOSTANDARD TMDS_33} [get_ports {hdmi_d_n[2]}]  ;# HDMI data 2 -
#set_property -dict {PACKAGE_PIN N18 IOSTANDARD TMDS_33} [get_ports {hdmi_d_p[2]}]  ;# HDMI data 2 +
#set_property -dict {PACKAGE_PIN P16 IOSTANDARD LVCMOS33} [get_ports {hdmi_hpd}]  ;# HDMI plug detect
#set_property -dict {PACKAGE_PIN T17 IOSTANDARD LVCMOS33} [get_ports {hdmi_scl}]  ;# HDMI I2C clock
#set_property -dict {PACKAGE_PIN R18 IOSTANDARD LVCMOS33} [get_ports {hdmi_sda}]  ;# HDMI I2C data
#set_property -dict {PACKAGE_PIN K9 IOSTANDARD LVCMOS33} [get_ports {vp}]  ;# Thumbwheel analog +
#set_property -dict {PACKAGE_PIN L10 IOSTANDARD LVCMOS33} [get_ports {vn}]  ;# Thumbwheel analog -
#set_property -dict {PACKAGE_PIN U12 IOSTANDARD LVCMOS33} [get_ports {servo[0]}]  ;# Servo 1
#set_property -dict {PACKAGE_PIN V12 IOSTANDARD LVCMOS33} [get_ports {servo[1]}]  ;# Servo 2
#set_property -dict {PACKAGE_PIN T15 IOSTANDARD LVCMOS33} [get_ports {servo[2]}]  ;# Servo 3
#set_property -dict {PACKAGE_PIN V13 IOSTANDARD LVCMOS33} [get_ports {servo[3]}]  ;# Servo 4

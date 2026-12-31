# Find a pin

Type a part, a pin or a word, such as `button`, `N20` or `servo`.

<input id="pin-filter" type="search" placeholder="Filter pins..." aria-label="Filter pins">

- **FPGA** pins go in your Vivado pin file (`.xdc`).
- **Processor** pins (MIO) are used from C by number. They need no pin file.

Ready-made pin file with every FPGA pin: [blackboard_revD.xdc](blackboard_revD.xdc). Uncomment only the lines you need.

| Part | Pin | Side | Name in the pin file | Note |
|---|---|---|---|---|
| Clock, 100 MHz | **H16** | FPGA | `clk` | Board clock |
| Pmod JA1N | **F17** | FPGA | `ja1n` | Name as in RealDigital code |
| Pmod JA2P | **G19** | FPGA | `ja2p` | Name as in RealDigital code |
| Pmod JA2N | **G20** | FPGA | `ja2n` | Name as in RealDigital code |
| Pmod JA3P | **E18** | FPGA | `ja3p` | Name as in RealDigital code |
| Pmod JA3N | **E19** | FPGA | `ja3n` | Name as in RealDigital code |
| Pmod JA4P | **E17** | FPGA | `ja4p` | Name as in RealDigital code |
| Pmod JA4N | **D18** | FPGA | `ja4n` | Name as in RealDigital code |
| Pmod JB1P | **D19** | FPGA | `jb1p` | Name as in RealDigital code |
| Pmod JB1N | **D20** | FPGA | `jb1n` | Name as in RealDigital code |
| Pmod JB2P | **F19** | FPGA | `jb2p` | Name as in RealDigital code |
| Pmod JB2N | **F20** | FPGA | `jb2n` | Name as in RealDigital code |
| Pmod JB3P | **C20** | FPGA | `jb3p` | Name as in RealDigital code |
| Pmod JB3N | **B20** | FPGA | `jb3n` | Name as in RealDigital code |
| Pmod JB4P | **B19** | FPGA | `jb4p` | Name as in RealDigital code |
| Pmod JB4N | **A20** | FPGA | `jb4n` | Name as in RealDigital code |
| Pmod JC1 | **V15** | FPGA | `jc1` | Name as in RealDigital code |
| Pmod JC2 | **W15** | FPGA | `jc2` | Name as in RealDigital code |
| Pmod JC3 | **V16** | FPGA | `jc3` | Name as in RealDigital code |
| Pmod JC4 | **T16** | FPGA | `jc4` | Name as in RealDigital code |
| Pmod JC7 | **M19** | FPGA | `jc7` | Name as in RealDigital code |
| Pmod JC8 | **G14** | FPGA | `jc8` | Name as in RealDigital code |
| Pmod JC9 | **G17** | FPGA | `jc9` | Name as in RealDigital code |
| Pmod JC10 | **G15** | FPGA | `jc10` | Name as in RealDigital code |
| Motion sensor: clock | **H20** | FPGA | `gyro_spc` | LSM9DS1 |
| Motion sensor: data to sensor | **J19** | FPGA | `gyro_sdi` | LSM9DS1 |
| Motion sensor: data from accelerometer and gyroscope | **J20** | FPGA | `gyro_sdo_ag` | LSM9DS1 |
| Motion sensor: data from magnetometer | **L17** | FPGA | `gyro_sdo_m` | LSM9DS1 |
| Motion sensor: select accelerometer and gyroscope | **K17** | FPGA | `gyro_ss_ag` | LSM9DS1 |
| Motion sensor: select magnetometer | **K16** | FPGA | `gyro_ss_m` | LSM9DS1 |
| Motion sensor: magnetometer data ready | **L20** | FPGA | `gyro_drdy_m` | LSM9DS1 |
| Motion sensor: accelerometer and gyroscope interrupt | **M20** | FPGA | `gyro_int1_ag` | LSM9DS1 |
| Motion sensor: magnetometer interrupt | **L19** | FPGA | `gyro_int_m` | LSM9DS1 |
| Motion sensor: data enable | **J14** | FPGA | `imu_den` |  |
| Audio out left | **G18** | FPGA | `audio_l` |  |
| Pmod JA1P | **F16** | FPGA | `ja1p` | RealDigital code also calls it the right speaker, but the headphone plug is not connected to it |
| Microphone data | **L14** | FPGA | `mic_data` |  |
| Microphone clock | **N15** | FPGA | `mic_clk` |  |
| Wi-Fi module serial link 2, receive | **U14** | FPGA | `esp_rxd` | ESP32; name from the FPGA side |
| Wi-Fi module serial link 2, send | **U15** | FPGA | `esp_txd` | ESP32; name from the FPGA side |
| Switch SW0 | **R17** | FPGA | `sw[0]` |  |
| Switch SW1 | **U20** | FPGA | `sw[1]` |  |
| Switch SW2 | **R16** | FPGA | `sw[2]` |  |
| Switch SW3 | **N16** | FPGA | `sw[3]` |  |
| Switch SW4 | **R14** | FPGA | `sw[4]` |  |
| Switch SW5 | **P14** | FPGA | `sw[5]` |  |
| Switch SW6 | **L15** | FPGA | `sw[6]` |  |
| Switch SW7 | **M15** | FPGA | `sw[7]` |  |
| Switch SW8 | **T10** | FPGA | `sw[8]` |  |
| Switch SW9 | **T12** | FPGA | `sw[9]` |  |
| Switch SW10 | **T11** | FPGA | `sw[10]` |  |
| Switch SW11 | **T14** | FPGA | `sw[11]` |  |
| Button BTN0 | **W14** | FPGA | `btn[0]` |  |
| Button BTN1 | **W13** | FPGA | `btn[1]` |  |
| Button BTN2 | **P15** | FPGA | `btn[2]` |  |
| Button BTN3 | **M14** | FPGA | `btn[3]` |  |
| LED LD0 | **N20** | FPGA | `led[0]` |  |
| LED LD1 | **P20** | FPGA | `led[1]` |  |
| LED LD2 | **R19** | FPGA | `led[2]` |  |
| LED LD3 | **T20** | FPGA | `led[3]` |  |
| LED LD4 | **T19** | FPGA | `led[4]` |  |
| LED LD5 | **U13** | FPGA | `led[5]` |  |
| LED LD6 | **V20** | FPGA | `led[6]` |  |
| LED LD7 | **W20** | FPGA | `led[7]` |  |
| LED LD8 | **W19** | FPGA | `led[8]` |  |
| LED LD9 | **Y19** | FPGA | `led[9]` |  |
| Colour LED LD11 red | **Y14** | FPGA | `ld11_r` |  |
| Colour LED LD11 green | **Y16** | FPGA | `ld11_g` |  |
| Colour LED LD11 blue | **Y17** | FPGA | `ld11_b` |  |
| Colour LED LD10 red | **W18** | FPGA | `ld10_r` |  |
| Colour LED LD10 green | **W16** | FPGA | `ld10_g` |  |
| Colour LED LD10 blue | **Y18** | FPGA | `ld10_b` |  |
| Display digit 0 | **K19** | FPGA | `seg_an[0]` |  |
| Display digit 1 | **H17** | FPGA | `seg_an[1]` |  |
| Display digit 2 | **M18** | FPGA | `seg_an[2]` |  |
| Display digit 3 | **L16** | FPGA | `seg_an[3]` |  |
| Display segment A | **K14** | FPGA | `seg[0]` |  |
| Display segment B | **H15** | FPGA | `seg[1]` |  |
| Display segment C | **J18** | FPGA | `seg[2]` |  |
| Display segment D | **J15** | FPGA | `seg[3]` |  |
| Display segment E | **M17** | FPGA | `seg[4]` |  |
| Display segment F | **J16** | FPGA | `seg[5]` |  |
| Display segment G | **H18** | FPGA | `seg[6]` |  |
| Display decimal point | **K18** | FPGA | `seg_dp` |  |
| HDMI clock - | **U19** | FPGA | `hdmi_clk_n` | TMDS_33 |
| HDMI clock + | **U18** | FPGA | `hdmi_clk_p` | TMDS_33 |
| HDMI data 0 - | **V18** | FPGA | `hdmi_d_n[0]` | TMDS_33 |
| HDMI data 0 + | **V17** | FPGA | `hdmi_d_p[0]` | TMDS_33 |
| HDMI data 1 - | **P18** | FPGA | `hdmi_d_n[1]` | TMDS_33 |
| HDMI data 1 + | **N17** | FPGA | `hdmi_d_p[1]` | TMDS_33 |
| HDMI data 2 - | **P19** | FPGA | `hdmi_d_n[2]` | TMDS_33 |
| HDMI data 2 + | **N18** | FPGA | `hdmi_d_p[2]` | TMDS_33 |
| HDMI plug detect | **P16** | FPGA | `hdmi_hpd` |  |
| HDMI I2C clock | **T17** | FPGA | `hdmi_scl` |  |
| HDMI I2C data | **R18** | FPGA | `hdmi_sda` |  |
| Thumbwheel analog + | **K9** | FPGA | `vp` | Potentiometer; analog input |
| Thumbwheel analog - | **L10** | FPGA | `vn` | Potentiometer; analog input |
| Servo 1 | **U12** | FPGA | `servo[0]` |  |
| Servo 2 | **V12** | FPGA | `servo[1]` |  |
| Servo 3 | **T15** | FPGA | `servo[2]` |  |
| Servo 4 | **V13** | FPGA | `servo[3]` |  |
| Colour LED LD8 red | **MIO 17** | Processor |  |  |
| Colour LED LD8 green | **MIO 18** | Processor |  |  |
| Colour LED LD8 blue | **MIO 16** | Processor |  |  |
| Button BTN4 | **MIO 50** | Processor |  |  |
| Button BTN5 | **MIO 51** | Processor |  |  |
| Temperature sensor SCL | **MIO 20** | Processor |  | LM75B, I2C1, address 0x48 |
| Temperature sensor SDA | **MIO 21** | Processor |  | LM75B, I2C1, address 0x48 |
| Temperature alarm | **MIO 24** | Processor |  |  |
| USB messages, board to computer | **MIO 48** | Processor |  | UART 1, 115200 |
| USB messages, computer to board | **MIO 49** | Processor |  | UART 1, 115200 |
| Flash (QSPI) | **MIO 1-6, 8** | Processor |  |  |
| microSD card | **MIO 40-45** | Processor |  | SD 0 |
| microSD card detect | **MIO 47** | Processor |  |  |
| Wi-Fi module serial | **MIO 14-15** | Processor |  | ESP32, UART 0 |
| Wi-Fi module SPI | **MIO 10-13** | Processor |  | ESP32, SPI 1 |
| Wi-Fi module enable | **MIO 26** | Processor |  | ESP32 |
| Wi-Fi module boot mode | **MIO 25** | Processor |  | ESP32 |
| USB host port | **MIO 28-39** | Processor |  | USB 0 |
| USB host reset | **MIO 46** | Processor |  |  |

Source: RealDigital's rev D self-test files. The schematic has not been checked yet.

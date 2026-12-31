# Blackboard rev D: every part and how C reaches it

Made 2026-12-29 from RealDigital's rev D self-test files, processor settings and
reference pages (links at the end). The schematic has not been checked yet.

**How to read "Reach"**
- **Direct**: wired to the processor. C can use it with no FPGA circuit.
- **Circuit**: wired to the FPGA. C needs a circuit in between, built once.
- **Special**: needs a bigger circuit or a lot of software.

**Level**: 1 easy, 2 medium, 3 hard. This is a judgement, not a measurement.

**Tested**: only what has run on this board in this project.

## Direct: C only

| Part | Connection | Level | Tested |
|---|---|---|---|
| USB messages to and from the computer | UART 1, MIO 48-49, 115200 | 1 | Yes |
| Timers and interrupts | Inside the processor | 1-2 | Yes |
| RGB LED "LD8" (name from RealDigital's code) | MIO 17 red, 18 green, 16 blue | 1 | Yes |
| Buttons BTN4, BTN5 | MIO 50, 51 | 1 | BTN4 yes |
| Temperature sensor (LM75B) | I2C address 0x48, MIO 20-21, alarm on MIO 24 | 2 | Yes, not the alarm |
| Thumbwheel (potentiometer) | Analog input Vp/Vn, pins K9 and L10. Read through the processor's own XADC link | 2 | Yes |
| Flash, 16 MB | QSPI, MIO 1-6 and 8 | 2 | Yes |
| microSD card | SD 0, MIO 40-45, card detect MIO 47 | 2 | Starting from it: yes. Writing files from C: yes |
| Memory, 512 MB DDR3 | Memory controller | 1 | Yes |
| Wi-Fi and Bluetooth (ESP32) | UART 0 MIO 14-15; SPI 1 MIO 10-13; enable MIO 26; boot mode MIO 25 | 3 | Wi-Fi search and Bluetooth messages yes |
| USB host port | USB 0, MIO 28-39, reset MIO 46 | 3 | No |

Note: RealDigital's temperature page says I2C0, but its rev D settings turn on
I2C1 on MIO 20-21. Our test shows I2C1 is right.

## Circuit: C after one shared circuit

| Part | FPGA pins | Circuit block | Level | Tested |
|---|---|---|---|---|
| 10 LEDs, LD0-LD9 | N20 P20 R19 T20 T19 U13 V20 W20 W19 Y19 | AXI GPIO | 1 | Yes |
| 12 switches, SW0-SW11 | R17 U20 R16 N16 R14 P14 L15 M15 T10 T12 T11 T14 | AXI GPIO | 1 | Reading works |
| Buttons BTN0-BTN3 | W14 W13 P15 M14 | AXI GPIO | 1 | BTN0 yes |
| RGB LEDs LD10, LD11 (R G B) | LD10: W18 W16 Y18; LD11: Y14 Y16 Y17 | `rgb_pwm` | 2 | LD10 yes |
| 4-digit display | Digits 0-3: K19 H17 M18 L16; segments A-G: K14 H15 J18 J15 M17 J16 H18; point: K18 | `seven_seg` | 2 | Yes |
| 4 servo connectors | U12 V12 T15 V13 | `servo_pwm` | 2 | Pulses yes, no servo tried |
| Motion sensor (LSM9DS1): accelerometer, gyroscope, magnetometer | H20 J19 J20 L17 K17 K16; interrupts L20 M20 L19; data enable J14 | SPI 0 and `imu_join` | 2-3 | Accelerometer yes; gyroscope and magnetometer no |
| Pmod JA | F17 G19 G20 E18 E19 E17 D18 (F16 is shared with the right speaker) | Processor GPIO through the FPGA | 2 | Pins yes, no module tried |
| Pmod JB | D19 D20 F19 F20 C20 B20 B19 A20 | Same | 2 | Pins yes, no module tried |
| Pmod JC | V15 W15 V16 T16 M19 G14 G17 G15 | Same | 2 | Pins yes, no module tried |

## Special

| Part | FPGA pins | Why it is harder | Level | Tested |
|---|---|---|---|---|
| Microphone | Data L14, clock N15 | Loudness: `sound_level`. Recording: a continuous stream | 3 | Loudness yes, recording no |
| Audio out | Left G18 (right is not connected) | Notes: `tone_player`. Recordings: a continuous stream | 3 | Pitch yes, not listened to |
| HDMI output, up to 1080p | Clock U18/U19; data V17/V18, N17/P18, N18/P19; plug detect P16; I2C T17 R18 | Simple pictures: `hdmi_picture`. Photos need picture memory | 3 | Yes, on a monitor |
| Second ESP32 serial link | U14 U15 | Only for advanced ESP32 use | 3 | No |

## Other

- Board clock: 100 MHz on pin H16.
- JP1: servo power source. JP2: start-up mode. JP3: board power source.
- Extra power socket `EXTP`: use it if servos or Wi-Fi make the board reset.
- **Not in these documents:** a barometer or a separate real-time clock chip.
- Audio out: a headphone amplifier. Only the left side is connected to the chip (G18). The right input
  ends at solder point J15; F16 is Pmod JA pin 1. Source: rev D [circuit drawing](https://www.realdigital.org/downloads/bfea4bfc8ec2d05539fc8e2fa9cd66aa.pdf), page 8.
- Servo connectors: pin 1 ground, 2 power, 3 signal. JP1: pin 1 ground, 2 servo power, 3 the board's 5 V.
- Pmods: pins 5 and 11 ground, 6 and 12 3.3 V. Source: page 9.

## What this means for the plan

1. **No new circuit needed:** messages, LD0-LD9, LD8, BTN4, BTN5, temperature,
   timers, storing in flash. These come first and stay in Vitis.
2. **One [starter circuit](starter/README.md) (made):** switches, buttons, display, RGB LEDs, servos,
   motion sensor and the three Pmods.
3. **Separate later projects:** sound, HDMI, wireless, USB host.

RealDigital's rev D self-test project already contains a circuit for nearly all
of these. It was made for older tools, so it needs checking in 2026.1. Its code
and blocks use the BSD 3-Clause license: reuse is allowed if the copyright and
license text stay with it. Its website text and pictures are separate.

## Sources

- [Rev D self-test: pins, circuit script, C code](https://github.com/RealDigitalOrg/Blackboard)
- [RealDigital circuit blocks](https://github.com/RealDigitalOrg/VivadoIP)
- [Product page](https://www.realdigital.org/hardware/blackboard)
- [Introduction and overview](https://www.realdigital.org/doc/30280f10e43c47ef6966d0f59a70bde9)
- [Temperature sensor](https://www.realdigital.org/doc/04f9112babd3766d9dbb9a786c96ec14)

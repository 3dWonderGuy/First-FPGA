# The starter circuit

**You will make:** one circuit that connects most of the board to C. Build it
once, and later projects can stay in Vitis.

**Why is it needed?** The switches, the display, the servos and the motion sensor
are soldered to the FPGA half of the chip. That half is empty when the board
turns on, so to C these parts do not exist. This circuit is the wiring between.

![The finished drawing](img/drawing.png)

!!! note "Test status"
    Built in the Vivado 2026.1 window and run on a rev D board on 2026-12-29.
    C read the switches, and the motion sensor gave its ID and measured gravity.
    The number display, BTN0 and LD10 work. All Pmod pins pass a test. No servo or module was plugged in yet.

## What is inside, and why

| Block | Connects | Why it is there |
|---|---|---|
| `ps` | The processor | Runs your C |
| `gpio_led`, `gpio_in` | 10 LEDs; 12 switches and BTN0-BTN3 | A GPIO block is a mailbox: C leaves or reads a number, the wires follow |
| `seven_seg` | Number display | The display can light only one digit at a time. The circuit switches digits every millisecond so C does not have to |
| `rgb_pwm` | LD10 and LD11 | An LED is only on or off. Switching it fast looks like brightness |
| `servo_pwm` | 4 servos | A servo needs an exact pulse every 20 ms. Hardware never gets distracted |
| `imu_join` | Motion sensor | The sensor is two chips with two answer wires, and the processor has one input |
| Pmod pins | JA, JB, JC | Straight to the processor's own GPIO |

**The pattern to notice:** C decides *what*, and the circuit handles *when*.
Anything that must happen at an exact moment belongs in the FPGA.

## Build it

1. Get the files: copy the folder
   [examples/starter](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/starter)
   and the file `presets/BlackBoard_revD_ps_presets.tcl` into one folder. On the
   computer used for this guide they are already in `~/fpga/starter`.
2. In Vivado, make a new project for part `xc7z007sclg400-1`. Add the four `.v`
   files as design sources and `pins.xdc` as constraints.
   [Circuit logic](../guide3_logic/README.md) has pictures of these clicks.
3. Click the **Tcl Console** tab at the bottom, type this with your own folder, and press Enter:

    ```tcl
    source ~/fpga/starter/draw.tcl
    ```

    ![Typing in the Tcl Console](img/tcl.png)

    **Why not draw it by hand?** You have done that in
    [Drawing a circuit](../guide4_drawing/README.md). Here it would be about
    a hundred of the same clicks, and one wrong wire is hard to find. The script
    does the same clicks in the same window. Open `draw.tcl` and compare it with
    the drawing.

4. Click **Generate Bitstream**, then **Yes** and **OK**. It took about two minutes here.
5. **File > Export > Export Hardware**, and choose **Include bitstream**. **Why?**
   The `.xsa` file tells Vitis which blocks exist and at which addresses.
6. In Vitis, make a new platform from that `.xsa`, called `starter_platform`. Set
   **standalone_stdin** and **standalone_stdout** to `ps7_uart_1`, or messages will
   not reach your computer. The [full first project](../gui_guide/README.md) shows both.

Now make [C8: Switches and the number display](../c/08_switches.md).

## What C sees

| Address | Meaning |
|---|---|
| `0x4120_0000` | LEDs, bit 0 is LD0 |
| `0x4121_0000` | Switches, bit 0 is SW0 |
| `0x4121_0008` | BTN0 to BTN3 |
| `0x4122_0000` | Display: bits 0-15 the four digits, 16-19 the points, 20-23 switch a digit off |
| `0x4123_0000`, `0x4123_0008` | LD10 and LD11 colours as `0x00RRGGBB` |
| `0x4124_0000`, `0x4124_0008` | Servo pulses in microseconds: 1 and 2, then 3 and 4 |

## What is not in it yet

| Part | Why it waits |
|---|---|
| Wi-Fi and Bluetooth | No circuit needed: they use the processor's UART 0. See [the Wi-Fi scanner](../c/11_scanner.md) |
| Microphone | A separate copy adds it: see [the sound meter](../c/13_sound.md) |
| Sound output | Data never stops, so it needs a buffer in memory |
| HDMI | A separate copy adds it: see [a picture on a screen](../c/14_hdmi.md) |

The circuit uses about 7% of the chip's logic, so there is room for these.

## Read more (official)

- [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a) and [pulse width modulation](https://www.realdigital.org/doc/333049590c67cb553fc7f9880b2f79c3)
- [How a scanning display works](https://www.realdigital.org/doc/586fb4c3326dcd493a5774b2a6050f41)
- [Motion sensor](https://www.realdigital.org/doc/7f359f787e945b7fcacd96a02ecde123) and [the SPI controller](https://www.realdigital.org/doc/d1083e371f94b28e8868a69f17251767)
- [HDMI](https://www.realdigital.org/doc/189f72e0ee822643d7946fb639754841) and [audio](https://www.realdigital.org/doc/cb8179eb3d887abc0a1cafccf15f9db5)

RealDigital uses its own display block. Ours has different addresses, so their
C code for the display will not work here unchanged.

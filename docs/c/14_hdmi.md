# C14: A picture on a screen

**You will make:** the board shows colour bars on a monitor. Press a button and a
square appears, which you move by tilting the board.

**You will learn:** what a screen really needs, and why an FPGA is good at giving it.

!!! note "Test status"
    Built in the Vivado window and run on a rev D board on 2026-12-30. The simulation
    gave the right pictures, and the board sends 59.5 of them a second. A real monitor
    shows the colour bars. The square moves when
    the board is tilted. Stored in flash, it also starts by itself at power-on.

**You need:** a monitor or TV with HDMI, and a cable that fits the board.

## The idea

A video signal is not a picture. It is a **stream of dots that never stops**:
left to right, top to bottom, 25 million dots every second. The screen keeps
almost nothing. If you pause for a moment, the picture is gone.

| Part | Across | Down |
|---|---|---|
| What you see | 640 dots | 480 lines |
| Pause before the sync signal | 16 | 10 |
| Sync: "next line" or "next picture" | 96 | 2 |
| Pause after it | 48 | 33 |
| **Total** | **800** | **525** |

800 x 525 x 60 pictures is about 25 million, so one dot takes 40 nanoseconds.

**Why the pauses?** Old screens used a beam of electrons, which needed time to fly
back to the left. Those screens are gone, but the timing stayed.

**Why can't C do this alone?** The processor would have to deliver a dot every 40 ns
without ever being late. Our circuit does only that, forever. C just says where
the square is, 60 times a second.

## Part 1: Make the circuit bigger

1. In Vivado, open the starter project or the [sound project](13_sound.md). Then
   **File > Project > Save As**, and call it `hdmi`.
2. Get the folder [examples/hdmi](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/hdmi).
   On the computer used here it is `~/fpga/hdmi`.
3. In the **Tcl Console**, type this with your own folder:

    ```tcl
    source ~/fpga/hdmi/add_hdmi.tcl
    ```

4. **Generate Bitstream**, then **Export Hardware** with **Include bitstream**.
5. In Vitis, make a platform called `hdmi_platform` from the new `.xsa`. Set stdin
   and stdout to `ps7_uart_1`.

## Part 2: The program

Use the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_hdmi` |
| Platform | `hdmi_platform` |
| Source file | `~/fpga/c14_hdmi/main.c` |

```c
--8<-- "examples/c14_hdmi/main.c"
```

## What you should see

![Eight colour bars](img/hdmi_bars.png)

This picture comes from the simulation. **BTN0** changes to the square, **BTN1** changes its
colour, and **BTN2** puts it back in the middle.

## Keep it after power-off

**Run** is temporary. These steps store the program in the board's flash, so the
picture appears without a computer. **This replaces the program stored there now.**

1. Put **JP2 on JTAG** and turn the board off and on.
2. In Vitis, choose `my_hdmi` as the Component and click **Build**.
3. Click **Create Boot Image**. Wait until the three files appear, in this order:
   `fsbl.elf`, the `.bit`, your `.elf`. Fill in the two boxes at the bottom and click
   **Create Image**.

    ![Create Boot Image with the three files](img/hdmi_boot_image.png)

4. Choose **Vitis > Program Flash**. Fill in the form as in the picture. Vitis leaves
   **Image File**, **Offset** and **Verify after flash** empty, so check those three.
   Then click **Program**.

    ![The Program Flash form](img/hdmi_flash_form.png)

5. Wait about a minute for **Verify Operation successful** and **Flash Operation Successful**.

    ![The success messages](img/hdmi_flash_done.png)

6. Turn the board off, move **JP2 to QSPI** (the middle), and turn it on.

**Why three files?** At power-on the chip is empty. The bootloader wakes up the chip,
loads the circuit, and then starts your C program. The order in the list is the order
it works in.

The pictures use the project name `c14_hdmi`; yours is `my_hdmi`. More, including the SD card:
[Keep a program after power-off](../store/index.md).

## The circuit

```verilog
--8<-- "examples/hdmi/hdmi_picture.v"
```

## Why it works

- **Why colour bars first.** They need no C and no sensor. If they are right, then the
  cable, the clocks and all three colours work. Test the simple thing first.
- **Why eight bars.** Red, green and blue can each be on or off. That gives
  2 x 2 x 2 = 8 colours, from white to black.
- **Why ten bits for eight.** A long row of equal bits would leave the screen guessing
  where one bit ends. The code in `tmds_encode.v` avoids that and sends about as
  many ones as zeros.
- **Why two wires per signal.** One carries the opposite of the other, and the screen
  looks at the difference. Noise hits both wires the same way, so it cancels out.
- **Why a special part, OSERDES.** Each wire sends 250 million bits a second. Normal
  logic would struggle, so the chip has a fast sender beside each pin. We hand
  it ten bits at a time.
- **Why the position is taken between two pictures.** If C changed it halfway down the
  screen, the top and bottom of the square would not line up. This is called tearing.
- **Why no picture memory.** One picture of 640 x 480 needs about 900 kilobytes, and
  the FPGA has about 225. So the circuit works out each dot's colour the moment it is
  needed. Showing a photo would need the main memory, which is a bigger project.

## Now try this

1. Make the square bounce off the edges by itself.
2. Draw a second square that you must catch.
3. Change the bars to stripes that go across. Hint: use `v` instead of `h`.

## If something goes wrong

| What you see | Fix |
|---|---|
| "No screen connected" | Check the cable at both ends. A monitor that is asleep may also count as not connected |
| Black screen | Check the cable at both ends, and that the monitor is on. Choose the right input on the monitor. Try another one: a few do not accept 640 x 480 |
| Wrong colours | Tell us which bars you see: two wires may be swapped |
| The square moves the wrong way | Change `+` to `-` in the line that sets `x` or `y` |

## Read more (official)

- RealDigital: [HDMI on the Blackboard](https://www.realdigital.org/doc/189f72e0ee822643d7946fb639754841)
- RealDigital: [Analog and digital displays](https://www.realdigital.org/doc/594213b2335f9442054709263d61afe5), about the timing
- RealDigital: [The Clocking Wizard](https://www.realdigital.org/doc/ae6ce4fbf81065307776fd9d0911ec7d), another way to make the clocks

Next: [C15: Temperature logger](15_logger.md)

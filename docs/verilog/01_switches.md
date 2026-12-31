# V1: Switches to LEDs

**You will make:** a circuit where each switch controls the light above it.

**You will learn:** that Verilog describes wires, not steps. And the way every circuit goes: write it, **try
it in the simulation**, build it, load it.

!!! note "Test status"
    Made by hand in the Vivado window on 2026-12-30. The simulation tried all 1024 switch positions,
    with 0 wrong. On a rev D board, the lights follow the switches.

**You need:** only the board and Vivado. No Vitis, no C.

## The idea

A C program is a **list of steps**. The processor does one after the other.

Verilog is a **drawing in words**. You say which parts exist and how they are connected. Nothing
runs from top to bottom. All of it exists at the same time, like the wires in a house.

```verilog
--8<-- "examples/v1_switches/switches.v"
```

| Piece | Meaning |
|---|---|
| `module switches ( ... );` | A box with a name. The list shows the wires that go in and out |
| `input wire [9:0] sw` | Ten wires coming in, numbered 9 down to 0 |
| `output wire [9:0] led` | Ten wires going out |
| `assign led = sw;` | Connect them, for ever |
| `endmodule` | The end of the box |

## Part 1: Make the project

1. In Vivado, click **New Project**, then **Next** if there is a welcome page. Name it `my_switches`, choose where to
   keep it, and click **Next**.

    ![Project name](img/v1_name.png)

2. Keep **RTL Project** and tick **Do not specify sources at this time**. Click **Next**.

    RTL means you describe the circuit yourself. That is what we always do.

3. Search for `xc7z007sclg400-1`, **click it in the list**, then **Next** and **Finish**.

    ![Choosing the chip](img/v1_chip.png)

    **Why so exact?** The name says which chip, which case and how fast. With another chip, the pins would
    be in other places.

## Part 2: Write the circuit

1. Click **Add Sources**. There are three kinds of files:

    ![Three kinds of sources](img/v1_kinds.png)

    | Kind | What it is for | Goes on the board? |
    |---|---|---|
    | Constraints | Which chip pin each wire uses | It guides the build |
    | Design sources | The circuit | Yes |
    | Simulation sources | A test for the circuit | No |

2. Choose **design sources**, **Next**, then **Create File**. Name it `switches`. Click **OK**, then **Finish**.

    ![Creating a file](img/v1_create.png)

3. Vivado asks for the wires in a table. Skip it: click **OK**, then **Yes**. We type them ourselves.
4. In **Sources**, open **Design Sources** and double-click **switches**. Delete what is there, type the circuit from above,
   and save with **Ctrl+S**.

    ![The circuit in the editor](img/v1_editor.png)

    The small **green square** at the top right means that Vivado understands the code. If it is red, point at the red line next to
    your code to see why.

5. **Add Sources** again, now with **constraints**. Click **Add Files** and choose `pins.xdc` from
   [examples/v1_switches](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v1_switches).
   On the computer used here it is `~/fpga/v1_switches/pins.xdc`.

    **Why is this needed?** Your circuit says `sw[0]`. The chip has only pins with names such as `R17`. This file connects the two.
    You can look up any pin on the [pins page](../reference/pins.md).

## Part 3: Try it in the simulation

A build takes minutes, and on the board you only see the lights. In a simulation you see every wire, in seconds.

1. **Add Sources**, now with **simulation sources**. Add `switches_test.v` from the same folder.

    ```verilog
    --8<-- "examples/v1_switches/switches_test.v"
    ```

    This file plays your fingers and your eyes: it moves the switches, waits a little, and checks the lights.
    It has steps from top to bottom, because it is not a circuit. It is only a test.

2. Click **Run Simulation**, then **Run Behavioral Simulation**.

    ![The simulation menu](img/v1_run_sim.png)

3. Vivado stops after one microsecond. Click **Run All** at the top (the plain triangle, or press **F3**). The Tcl Console shows:

    ```text
    Tried 1024 combinations, 0 wrong
    ```

4. Click the **Untitled 1** tab and then **Zoom Fit** (the four arrows). Open `sw` and `led` with the small arrows.

    ![All switches and lights over time](img/v1_waves.png)

    Time goes from left to right. High means on. The lights at the bottom are an exact copy of the switches at the top.

5. Close the simulation with the **X** at the top right, and click **OK**.

## Part 4: Look at your circuit

Click **Open Elaborated Design**, then **OK**. Vivado draws what you wrote:

![Ten wires from sw to led](img/v1_drawing.png)

Nothing but wires. Close it with the **X** again. Look at this drawing in every project: if it surprises you, your code
says something else than you think.

## Part 5: Build it and load it

1. Click **Generate Bitstream**, then **Yes** and **OK**. It takes a minute or two.

    | Vivado does | Meaning |
    |---|---|
    | Synthesis | Turns your words into parts that this chip has |
    | Implementation | Chooses a place for each part and finds a way for each wire |
    | Bitstream | Writes that down as ones and zeros for the chip |

2. Choose **Open Hardware Manager** and click **OK**.

    ![The build is finished](img/v1_done.png)

3. Check that **JP2 is on JTAG**, USB is connected and the board is on. Click **Open target**, then **Auto Connect**.

    ![Connecting to the board](img/v1_connect.png)

4. Click **Program device**, then **Program**. The file is already filled in.

    ![Loading the circuit](img/v1_program.png)

## What you should see

Push up any switch from SW0 to SW9, and the light with the same number turns on. Try several at once.

This is temporary: turn the board off, and it is gone. To keep it, see
[Keep a program after power-off](../store/index.md).

## Why it matters

- **Why it feels instant.** There is no program that looks at the switches. The switch *is* connected to the light, and the
  signal needs only a few billionths of a second.
- **Why it uses no logic at all.** Open **Design Runs** at the bottom: the LUT column says **0**. A LUT is the smallest piece of
  logic in the chip. Wires alone need none.
- **Why the test tries everything.** Ten switches have 1024 positions. Nobody tests that by hand, but the simulation does
  it in a moment.
- **Compare it with C.** In [C8](../c/08_switches.md), a processor reads the switches and writes the lights again and again. It works
  too, but it needs a processor, a program and the starter circuit.

## Now try this

1. Turn it around: `assign led = ~sw;`. The `~` means "not". Run the simulation first. What does it say now, and why?
2. Swap the order: `assign led[0] = sw[9];`, and so on for each light.
3. Break something on purpose: delete a `;` and look at the message. You will see it again some day.

## If something goes wrong

| What you see | Fix |
|---|---|
| The build stops with `NSTD-1` or `UCIO-1` | A wire has no pin. Is `pins.xdc` added? Do the names match exactly? |
| **Generate Bitstream** is not where it was | The list on the left moved, because something above it is open |
| Program device is grey | The board is not connected. **Open target** first |
| No lights | Is a switch from SW0 to SW9 up? SW10 and SW11 are not used here |

## Read more (official)

- RealDigital: [Controlling LEDs with switches](https://www.realdigital.org/doc/e3f19ac552a3f11020a8db62c525b2c4)
- RealDigital: [A first look at Verilog](https://www.realdigital.org/doc/0bb58d31f393f8a7c6b5ac4a0d84876e)
- RealDigital: [Your first Vivado project](https://www.realdigital.org/doc/4ddc6ee53d1a2d71b25eaccc29cdec4b)

**Next:** [V2: Logic with switches](02_gates.md)

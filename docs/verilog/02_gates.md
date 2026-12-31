# V2: Logic with switches

**You will make:** two switches that go into seven gates, each with its own light.

**You will learn:** what AND, OR, XOR and NOT do, how to write them in Verilog, and what the chip really uses
instead of gates.

!!! note "Test status"
    The simulation tried all four switch positions, with 0 wrong. On a rev D board, the lights
    match the table below (2026-12-30).

**You need:** only the board and Vivado. Do [V1](01_switches.md) first: the clicks are the same, so this page only shows
what is new.

## The idea

A **gate** is a tiny circuit that answers one question about its inputs. Every digital device, also a processor, is made of
these few questions, asked very many times.

| Gate | Verilog | The question | Light |
|---|---|---|---|
| AND | `a & b` | Are both on? | LD0 |
| OR | `a | b` | Is at least one on? | LD1 |
| XOR | `a ^ b` | Is exactly one on? | LD2 |
| NOT | `~a` | Is `a` off? | LD3 |
| NAND | `~(a & b)` | Is it *not* true that both are on? | LD4 |
| NOR | `~(a | b)` | Are both off? | LD5 |
| XNOR | `~(a ^ b)` | Are both the same? | LD6 |

## Part 1: The circuit

Make a project named `my_gates`, as in [V1](01_switches.md#part-1-make-the-project). Create the design source `gates`:

```verilog
--8<-- "examples/v2_gates/gates.v"
```

The seven `assign` lines are seven separate circuits. Their order does not matter. All of them work at the same time.

Then add two files from [examples/v2_gates](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v2_gates):

- `pins.xdc` as **constraints**
- `gates_test.v` as **simulation source**

## Part 2: Think first, then simulate

Cover the table below. Write down what you expect for each gate when only one switch is up. Then click
**Run Simulation**, **Run Behavioral Simulation**, and look in the **Tcl Console**:

```text
b a | AND OR XOR NOT NAND NOR XNOR
0 0 |  0   0   0   1   1    1   1
0 1 |  0   1   1   0   1    0   0
1 0 |  0   1   1   1   1    0   0
1 1 |  1   1   0   0   0    0   1
0 wrong
```

This is a **truth table**: one row for every possible input. Two switches have four positions, so four rows say
*everything* about the gate. Nothing is left to guess.

## Part 3: See the gates

Close the simulation and click **Open Elaborated Design**.

![AND, OR, XOR and four inverters](img/v2_gates.png)

- The first three are AND, OR and XOR. The triangles with a small circle are NOT.
- **There is no NAND symbol.** Vivado draws it as you wrote it: an AND, then a NOT. The green line at the bottom left brings the
  AND, OR and XOR answers back to three inverters.

This drawing shows **what you asked for**. It is not yet what the chip will use.

## Part 4: See what the chip really uses

1. Close the drawing. Click **Generate Bitstream**, **Yes**, **OK**, and wait.
2. When it is done, click **Cancel** in the box, then **Open Synthesized Design** on the left, and **Schematic** below it.

    ![Seven lookup tables](img/v2_luts.png)

    The gates are gone. There are only boxes named **LUT2** and **LUT1**. The triangles are the amplifiers at the pins: `IBUF` brings
    a signal in, `OBUF` sends it out.

3. Click the top LUT. In **Cell Properties**, click the small menu at the bottom right and choose **Truth Table**.

    ![Where to find Truth Table](img/v2_menu.png)

    ![The truth table inside the LUT](img/v2_table.png)

    That is your AND gate: four stored answers.

### Why there are no gates inside

A LUT (**l**ook**u**p **t**able) does not work anything out. It is a tiny memory. The inputs choose a row, and the stored answer comes out.

The factory cannot know which gates you will want. A chip full of AND gates is useless if you need ORs. A small memory can be
**any** gate: you only store other answers. That is what makes the chip programmable, and the bitstream is mostly
those answers plus the wiring.

| Gate | Answers from the bottom row to the top row | Vivado calls it |
|---|---|---|
| AND | 1 0 0 0 | `INIT 4'h8` |
| OR | 1 1 1 0 | `INIT 4'hE` |
| XOR | 0 1 1 0 | `INIT 4'h6` |
| NAND | 0 1 1 1 | `INIT 4'h7` |
| NOR | 0 0 0 1 | `INIT 4'h1` |
| XNOR | 1 0 0 1 | `INIT 4'h9` |

Compare NAND with AND: every answer is turned around. That is also why NAND is **not slower** here, although the first drawing showed
two gates. One table holds the final answer.

The real LUTs in this chip have six inputs, and one of them can hold two small functions. So your seven gates need
only **4** of the 14,400 LUTs.

## Part 5: Load it

Open the Hardware Manager, **Open target**, **Auto Connect**, **Program device**, as in
[V1](01_switches.md#part-5-build-it-and-load-it). JP2 must be on JTAG.

## What you should see

| SW1 | SW0 | Lights that are on |
|---|---|---|
| down | down | LD3, LD4, LD5, LD6 |
| down | up | LD1, LD2, LD4 |
| up | down | LD1, LD2, LD3, LD4 |
| up | up | LD0, LD1, LD6 |

**Lights are on while both switches are down.** That is right: NOT, NAND, NOR and XNOR answer "yes" to nothing.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Where you meet these gates

| Gate | Everyday use |
|---|---|
| AND | A machine starts only if the door is closed **and** the button is pressed |
| OR | The light inside a car: any open door turns it on |
| XOR | Two switches for one lamp on a staircase: either one changes it. Also adds two bits, which is the next project |
| NOT | A button that gives 0 when pressed |

## Now try this

1. **Staircase lamp:** look only at LD2. Move either switch, and it always changes. Why does OR not do that?
2. Add a third input `c` on SW2, and light LD7 when **at least two** of the three are up. You need two more lines in `pins.xdc`: find
   the pins on the [pins page](../reference/pins.md). Hint: which pairs can both be up?
3. Write `~a & ~b` for one light and compare it with NOR. They are always the same. This rule is called De Morgan's law.
4. Look at the truth table of your own circuit from step 2. How many LUTs did Vivado use?

## If something goes wrong

| What you see | Fix |
|---|---|
| All lights are the other way round | Check the `~` signs |
| You wrote `&&` or `!` and it still works | With single wires it is the same. With several wires, `&` works on each wire, and `&&` gives only one answer |
| `~a | b` gives a surprise | `~` belongs only to `a`. Use brackets: `~(a | b)` |
| No **Truth Table** in the menu | Click a box named LUT first, not a wire or a triangle |

## Read more (official)

- RealDigital: [Basic logic functions and truth tables](https://www.realdigital.org/doc/6f232ff281f48f7dfbae3f8bcd1276b8)
- RealDigital: [XOR and XNOR](https://www.realdigital.org/doc/983bf8a33cce6730caf2ce0a8e5d608b)
- RealDigital: [How gates are made from transistors](https://www.realdigital.org/doc/f5277015db0e08b6101744e08d5b67cb)
- RealDigital: [Guess the logic](https://www.realdigital.org/doc/d2bd5c118c93255213e38030eebfff36), a puzzle for your board
- AMD: [LUT2, with its truth table and INIT](https://docs.amd.com/r/en-US/ug953-vivado-7series-libraries/LUT2)

**Next:** [V3: The adder](03_adder.md)

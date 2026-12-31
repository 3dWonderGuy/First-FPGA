# V3: The adder

**You will make:** a circuit that adds two numbers from 0 to 15. You set them on the switches, and the lights show the answer.

**You will learn:** how to build a small block once and use it many times. This is how all big circuits are made.

!!! note "Test status"
    The simulation tried all 256 sums, with 0 wrong. On a rev D board, the lights
    showed the right answer for 1 + 1, 6 + 3 and 15 + 1 (2026-12-30).

**You need:** only the board and Vivado. Do [V1](01_switches.md) for the clicks and [V2](02_gates.md) for the gates first.

## The idea

Remember adding on paper. You go column by column, from the right. If a column gets too big, you **carry** a 1 to the
next one. Binary works the same way, only the digits are 0 and 1:

```text
carry     1 1 0
    6       1 1 0
  + 3       0 1 1
  ---------------
    9     1 0 0 1
```

So one column has **three** inputs: a digit from each number, and the carry from the column before. It has two outputs: its
own digit of the sum, and the carry for the next column. That block is called a **full adder**.

| a | b | carry in | How many are 1 | carry out | sum |
|---|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 | 0 |
| one of the three is 1 | | | 1 | 0 | 1 |
| two of the three are 1 | | | 2 | 1 | 0 |
| 1 | 1 | 1 | 3 | 1 | 1 |

Read the last two columns together: they are the count, written in binary.

## Part 1: One column

Make a project named `my_adder`, and create the design source `full_adder`:

```verilog
--8<-- "examples/v3_adder/full_adder.v"
```

- **Why XOR gives the sum:** XOR is 1 for exactly one 1. With three inputs in a row, it is 1 when the number of ones is odd. That is
  the last digit in binary.
- **Why there are two parts in the carry:** you carry if `a` and `b` are both 1. You also carry if one of them is 1 and a carry
  comes in.

## Part 2: Four columns

Create a second design source, `adder4`:

```verilog
--8<-- "examples/v3_adder/adder4.v"
```

| Piece | Meaning |
|---|---|
| `wire c1, c2, c3;` | Wires inside the circuit, with no pin. They bring the carry to the next column |
| `full_adder column0 ( ... );` | Put one full adder here, and call it `column0` |
| `.a(a[0])` | The wire `a` of the block is connected to `a[0]` of this circuit |
| `1'b0` | One bit with the value 0. The first column has no carry before it |

This is **not** like calling a function in C. A function is one piece of code that is used four times, one after the other. Here you get
**four separate adders** on the chip, and they all work at the same time.

After saving, **Sources** shows the four columns under `adder4`. The small symbol of three squares marks the **top module**: the one whose
wires go to the pins.

![adder4 with four full adders](img/v3_tree.png)

If Vivado chose the wrong one, right-click `adder4` and click **Set as Top**.

Now add two files from [examples/v3_adder](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v3_adder): `pins.xdc` as
**constraints** and `adder4_test.v` as **simulation source**. (`short_adder.v` is only for comparing. Leave it out for now.)

## Part 3: Simulate

Click **Run Simulation**, **Run Behavioral Simulation**, then **Run All**. The Tcl Console shows:

```text
Tried 256 sums, 0 wrong
```

Look at the waves too. They show numbers in hexadecimal, so select `a`, `b` and `sum`, right-click, and choose **Radix**, **Unsigned Decimal**.
Zoom in until you can read them:

![15 plus 4 is 19, 15 plus 5 is 20](img/v3_waves.png)

**Does the test really find mistakes?** Try it. In `full_adder.v`, change `(a ^ b)` at the end to only `a`, and simulate again. You get **56 wrong**
sums, and the first ones are listed. Then change it back. A test that you have never seen fail proves little.

## Part 4: See it

Click **Open Elaborated Design**.

![Four boxes in a row](img/v3_boxes.png)

Four boxes, as you wrote them. Follow a thin green line from `carry_out` of one box to `carry_in` of the next. The symbol with short lines
under `column0` is **ground**: that is the `1'b0`.

Click the **+** in a box to look inside:

![XOR, AND and OR gates in one column](img/v3_inside.png)

Five gates: two XOR, two AND and one OR. You can find each of them in your two `assign` lines.

## Part 5: Build and load

As in [V1](01_switches.md#part-5-build-it-and-load-it): **Generate Bitstream**, then **Open Hardware Manager**, **Auto Connect**, **Program device**.

## What you should see

SW0 to SW3 are the first number, SW4 to SW7 the second. LD0 to LD4 show the sum. Each place has a value:

| Place | Fifth | Fourth | Third | Second | First |
|---|---|---|---|---|---|
| First number | | SW3 | SW2 | SW1 | SW0 |
| Second number | | SW7 | SW6 | SW5 | SW4 |
| Sum | LD4 | LD3 | LD2 | LD1 | LD0 |
| **Value** | **16** | **8** | **4** | **2** | **1** |

Try these:

| Sum | Switches up | Lights on |
|---|---|---|
| 1 + 1 = 2 | SW0, SW4 | LD1 |
| 6 + 3 = 9 | SW1, SW2, SW4, SW5 | LD0, LD3 |
| 15 + 1 = 16 | SW0, SW1, SW2, SW3, SW4 | LD4 |
| 15 + 15 = 30 | SW0 to SW7 | LD1, LD2, LD3, LD4 |

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## The short way

Verilog can add by itself:

```verilog
--8<-- "examples/v3_adder/short_adder.v"
```

![One circle with a plus](img/v3_plus.png)

Which one is better? Both were built for this chip and compared:

| | Four full adders | `a + b` |
|---|---|---|
| Lines that do the work | 6 | 1 |
| Sums tested | 256, 0 wrong | 256, 0 wrong |
| LUTs in the chip | 4 | 4 |

**They cost exactly the same.** Vivado does not keep your gates. It looks at what the circuit must *do* and finds its own way to do it with
lookup tables. So in real projects, write `a + b`: it is shorter, and there is less to get wrong.

Then why build it by hand? Because now `+` is not magic any more. And the way of building, small blocks put together, is what
you will use for everything that has no ready sign.

## Why bigger adders are slow

15 + 1 is the hard case. Column 1 cannot know its answer before column 0 has made its carry, column 2 waits for column 1, and
so on. The carry runs through like falling dominoes.

With 4 bits nobody notices. With 32 bits it takes real time, and this limits how fast a circuit can run. For wide adders, Vivado uses special
fast carry wires in the chip (`CARRY4`). For only 4 bits it did not need them.

## Now try this

1. **Make it wrong:** connect `carry_in` of `column2` to `1'b0` instead of `c2`. Which sums are wrong now? Guess first, then simulate.
2. **Subtract:** use `.b(~b[0])` and so on in all four columns, and `1'b1` for the first carry. LD0 to LD3 now show `a - b`. Try 9 - 4.
   LD4 is on when the answer is not below zero.
3. **Compare:** make a light on LD9 that is on when both numbers are the same. Hint: `assign same = (a == b);`, and one more pin from the
   [pins page](../reference/pins.md).

## If something goes wrong

| What you see | Fix |
|---|---|
| `module 'full_adder' not found` | The file `full_adder.v` is not in **Design Sources**, or the name is spelled differently |
| The build says that `carry_in` has no pin | `full_adder` is the top module. Right-click `adder4`, **Set as Top** |
| The answer is always too small by 16 | `sum` has only 4 bits. Two 4-bit numbers need 5: `[4:0]` |
| A wire shows `Z` or `X` in the waves | It is not connected. Check the names after the dots |

## Read more (official)

- RealDigital: [Adders](https://www.realdigital.org/doc/21dd954e568975f7e97373e977e1ba52), the same adder, and a faster one that does not wait for the carry
- RealDigital: [Project 9: Adders, multipliers and comparators](https://www.realdigital.org/doc/0bb5bcc5527bc3161178769ce85e6463)

**Next:** [V4: A blinking light](04_blink.md)

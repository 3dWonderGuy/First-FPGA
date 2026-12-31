# D1: An adder from five gates

**You will make:** a circuit that adds, drawn with five gates and some wires. You write no Verilog.

**You will learn:** how to use Vivado as a drawing board, how gates become arithmetic, and what Vivado makes out of your drawing.

![The finished adder](img/d1_done.png)

!!! note "Test status"
    Drawn in Vivado 2026.1 and built without errors. The simulation tried all eight switch positions, with 0 wrong
    (2026-12-30). On a rev D board, the lights match the table for the switches.

**You need:** only the board and Vivado. It helps to know the gates from [V2](../verilog/02_gates.md). The same adder in Verilog is [V3](../verilog/03_adder.md).

## The idea: gates that add

Add three single bits: `a`, `b`, and a bit that was carried over from the place before. The answer is 0, 1, 2 or 3, so it needs two bits:

| a + b + carry_in | carry_out | sum |
|---|---|---|
| 0 | 0 | 0 |
| 1 | 0 | 1 |
| 2 | 1 | 0 |
| 3 | 1 | 1 |

You do the same on paper: 7 + 5 is 2, carry 1. Here it is 1 + 1 = 0, carry 1.

Now ask two questions:

- **When is `sum` 1?** When one or three of the bits are 1, so when their number is odd. This is what XOR does. Two XORs in a row do it for three bits.
- **When is `carry_out` 1?** When at least two bits are 1. Either `a` **and** `b` are both 1, **or** exactly one of them is, **and** `carry_in` is 1 too.

Read the last sentence again: "and", "or", "exactly one" are gates. So the sentence *is* the drawing:

| Block | Inputs | Answers the question |
|---|---|---|
| `xor_1` | a, b | Is exactly one of them 1? |
| `xor_2` | `xor_1`, carry_in | Is the number of ones odd? This is `sum` |
| `and_1` | a, b | Are both 1? |
| `and_2` | `xor_1`, carry_in | Exactly one, and the carry too? |
| `or_1` | `and_1`, `and_2` | Is one of these two true? This is `carry_out` |

`xor_1` is used twice. That is a good habit: work it out once, and use the wire in two places.

## Part 1: The sheet of paper

1. **Create Project**, name `my_adder_drawing`, folder `~/fpga`, chip `xc7z007sclg400-1`, as in [V1](../verilog/01_switches.md#part-1-make-the-project).
2. **Add Sources > Add or create constraints**: `~/fpga/d1_adder/pins.xdc`.
3. **Create Block Design** on the left, name `system`, **OK**. You get an empty sheet.

## Part 2: The gates

1. Click **+**, type `vector logic`, and double-click **Inline Utility Vector Logic**.

    ![Choose the block](img/d1_block.png)

    There are two with nearly the same name. *Inline* is the newer one: it becomes one line of Verilog, and it builds faster.

2. A gate appears. Double-click it. Set **C_SIZE** to `1` and choose **xor**, then **OK**.

    ![The settings](img/d1_settings.png)

    **What is C_SIZE?** How many equal gates are in the block. With 8, you get eight gates next to each other, for 8 wires. We need one.

    !!! warning "Look twice"
        After you type the `1`, the first click may only end the typing and not choose **xor**. Look at the round button before you click **OK**. This happened while this page was made.

3. Click the block once, and in **Block Properties** change its name to `xor_1`.
4. Make the other four in the same way: `xor_2` (xor), `and_1` and `and_2` (and), `or_1` (or). Copy and paste with **Ctrl+C** and **Ctrl+V** is quicker, but check the setting and the name.

![Five gates](img/d1_five.png)

The symbols are the real ones that engineers use everywhere: AND is flat at the back, OR is curved, and XOR is an OR with a second line.

## Part 3: The wires

Move the mouse to **Res** on `xor_1` until you see a pencil. Then drag to **Op1** on `xor_2`.

![The first wire](img/d1_wire.png)

`Op1` and `Op2` are the inputs, `Res` is the result. For these gates, it does not matter which of the two inputs you use.

Draw these too:

| From | To |
|---|---|
| `xor_1` Res | `and_2` Op2 |
| `and_1` Res | `or_1` Op1 |
| `and_2` Res | `or_1` Op2 |

## Part 4: Out to the switches and lights

Right-click **Op1** of `xor_1` and choose **Make External**. Click the new port and rename it to `a`.

![Make External](img/d1_external.png)

| Pin | New port |
|---|---|
| `xor_1` Op1 | `a` |
| `xor_1` Op2 | `b` |
| `xor_2` Op2 | `carry_in` |
| `xor_2` Res | `sum` |
| `or_1` Res | `carry_out` |

Three wires are still missing. Drag from the ports: `a` to `and_1` Op1, `b` to `and_1` Op2, and `carry_in` to `and_2` Op1.

**Why rename?** `pins.xdc` says which leg of the chip belongs to which name. It knows `a`, but not `Op1_0`.

Click **Regenerate Layout** (the round arrow), and compare with the picture at the top. Then press **F6** to check and **Ctrl+S** to save.

## Part 5: Wrap it and build it

1. In **Sources**, right-click `system` and choose **Create HDL Wrapper**, then **OK**.

    **Why?** Vivado builds Verilog, and your drawing is not Verilog yet. The wrapper is a small Verilog file around it, and Vivado writes it for you.

2. **Generate Bitstream**, then load it as in [V1](../verilog/01_switches.md#part-5-build-it-and-load-it).

## What you should see

SW0 is `a`, SW1 is `b`, SW2 is `carry_in`. LD0 is `sum`, LD1 is `carry_out`.

- One switch up: only LD0. That is 1.
- Two switches up, no matter which: only LD1. That is 2.
- All three up: both lights. That is 3.

The circuit counts how many switches are up.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## The surprise: look what Vivado wrote

Open `system.v` under the wrapper in **Sources**. In the middle you find this:

```verilog
assign and_1_Res = a & b;
assign and_2_Res = carry_in & xor_1_Res;
assign carry_out = and_1_Res | and_2_Res;
assign xor_1_Res = a ^ b;
assign sum = xor_1_Res ^ carry_in;
```

**Five gates, five lines.** Your drawing and this text are the same circuit. So drawing is not "without Verilog" for Vivado, only for you.

And the chip does not contain your five gates either. It has small tables (LUTs, see [V2](../verilog/02_gates.md)), and all five gates together fit into **one** of them. The chip has 14,400.

## When do you draw, and when do you write?

| Draw | Write Verilog |
|---|---|
| You connect finished blocks: processor, memory, GPIO | You invent something new |
| You want to *see* how the parts belong together | There are many equal parts, or rules like "if this, then that" |
| Up to about twenty blocks | More than that: a drawing becomes a plate of spaghetti |

For four bits, you would draw this adder four times. In [V3](../verilog/03_adder.md), it is four lines. And there is a third way: Vivado has a finished **Adder/Subtracter** block.

## Test it without the board

`adder_test.v` in the same folder tries all eight positions. Add it as a **simulation source** and click **Run Simulation**:

```text
a b carry_in | carry_out sum
0 0    0     |     0      0
0 0    1     |     0      1
0 1    0     |     0      1
0 1    1     |     1      0
1 0    0     |     0      1
1 0    1     |     1      0
1 1    0     |     1      0
1 1    1     |     1      1
0 wrong
```

A test does not care if the circuit was drawn or written.

## Now try this

1. Build a **voter** for three people: the light is on if at least two say yes. Look closely: you already have it.
2. Make a **half adder**, with only `a` and `b`. How many gates can you remove?
3. Right-click the five gates and choose **Create Hierarchy**. Now it is one block. Copy it, and connect two of them to add two-bit numbers.
4. Use a gate block with **not** to make LD0 the other way round.

## If something goes wrong

| What you see | Fix |
|---|---|
| `Unspecified I/O Standard` or `Unconstrained Logical Port` | A port has the wrong name. Compare it with `pins.xdc` |
| A light is always right except for one position | One gate has the wrong kind. Look at the symbols |
| Vivado says a pin is not connected | One of the three wires from the ports is missing |
| **Generate Bitstream** finds nothing to build | The HDL wrapper is missing |

## Read more (official)

- RealDigital: [IP Integrator](https://www.realdigital.org/doc/5d91d176541c7ce2639afe249e6783ea), about drawings with blocks

**Next:** [D2: Your own block, used four times](02_adder4.md)

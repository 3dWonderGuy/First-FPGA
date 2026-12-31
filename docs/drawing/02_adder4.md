# D2: Your own block, used four times

**You will make:** a circuit that adds two numbers from 0 to 15, out of four copies of your adder from [D1](01_adder.md).

**You will learn:** how to pack a drawing into one block, how to split and join bundles of wires, and why big circuits are made of small ones.

![The finished drawing](img/d2_done.png)

!!! note "Test status"
    Drawn in Vivado 2026.1. The simulation tried all 256 pairs of numbers, with 0 wrong (2026-12-30).
    On a rev D board, the lights show the right sums.

**You need:** only the board and Vivado, and your project from D1.

## The idea

In D1, five gates added three single bits. To add 4-bit numbers, you could draw 20 gates with about 40 wires. Nobody can read that, and one wrong wire is hard to find.

Do it like you add on paper: place by place, from right to left, always with the same rule. The rule is your adder. So we need it **four times**, and each one gives its carry to the next:

```mermaid
flowchart LR
    Z[0] --> A0[add_0]
    A0 -- carry --> A1[add_1]
    A1 -- carry --> A2[add_2]
    A2 -- carry --> A3[add_3]
    A3 -- "carry = the fifth bit" --> S[sum]
```

Engineers call this **hierarchy**: once a part works, you put it into a box, give it a name, and stop thinking about its inside. A whole processor is made this way.

## Part 1: Pack the gates into one block

1. Open your project from D1. **File > Project > Save As**, name `my_adder4`.
2. Remove the old pin file from the project (right-click it in **Sources**, **Remove File from Project**), and add `~/fpga/d2_adder4/pins.xdc` instead. The names of the switches are different now.
3. Open the drawing. Press **Ctrl+A** to select everything. Then right-click and choose **Create Hierarchy...**

    ![Create Hierarchy](img/d2_menu.png)

4. Name it `add_0`. The box with **Move '5' selected blocks** must be ticked.

    ![The name](img/d2_name.png)

Now it is one block:

![One block](img/d2_one.png)

The pins have the names of your ports: `a`, `b`, `carry_in`. This is why good names in D1 were worth it. The small **+** in the corner opens the block, and you see your five gates again.

## Part 2: Copy it

1. Click each of the five ports outside, and delete them with **Delete**. If some green ends of wires stay, delete them too.
2. Click `add_0`, press **Ctrl+C**, then **Ctrl+V** three times. Vivado names them `add_1`, `add_2`, `add_3`.

![Four blocks](img/d2_four.png)

## Part 3: The carry chain

Drag from **carry_out** of `add_0` to **carry_in** of `add_1`. Then from `add_1` to `add_2`, and from `add_2` to `add_3`.

![The first carry wire](img/d2_carry.png)

The first adder has nobody before it. It still needs a value, so add the block **Inline Constant** with **Const Width** 1 and **Const Val** `0`, and connect it to **carry_in** of `add_0`.

**Why not just leave it open?** You should always decide what a wire is. An open input is easy to forget, and then nobody knows if you wanted it so. Watch out: this block starts with the value 1!

## Part 4: Split the numbers

We want `a` as one bundle of four wires, from four switches. But each adder needs only one of them.

1. Right-click an empty place and choose **Create Port...**: name `a`, direction **Input**, tick **Create vector** from `3` to `0`. The same for `b`. Then `sum`: **Output**, from `4` to `0`.
2. Add a block **Inline Slice**. It picks some wires out of a bundle.

    ![The slice](img/d2_slice.png)

    **Din Width** is 4, because the bundle has four wires. **From** and **Down To** say which ones you want: `0` and `0` for the first wire.

3. You need eight of them: for `a` with 0, 1, 2, 3, and for `b` with 0, 1, 2, 3. Name them `a_bit0` and so on. Copy and paste helps.
4. Connect `a` to the four `a_bit` slices, and each slice to its adder. The same for `b`.

**A slice is not a circuit.** It uses nothing in the chip. It only says "this wire of the bundle". In Verilog, it is `a[2]`.

## Part 5: Join the answer

1. Add the block **Inline Concat** and set **Number of Ports** to `5`. Name it `together`.
2. Connect `sum` of `add_0` to **In0**, of `add_1` to **In1**, and so on. **In4** gets the **carry_out** of `add_3`.
3. Connect **dout** to the port `sum`.

**Why five bits for the answer?** 15 + 15 = 30, and four bits end at 15. The last carry is the fifth bit.

**In0 is the lowest bit.** If you turn the order around, 1 + 0 gives 16.

!!! warning "Not every name is allowed"
    Vivado refuses the name `join`: *cannot be used because it is a keyword in a Hardware Description Language*. Your drawing becomes Verilog, and there the word already has a meaning.

Then **Regenerate Layout**, **F6** and **Ctrl+S**.

## Part 6: Build it

Make the wrapper again if Vivado asks for it. Then **Generate Bitstream**, and load it as in [V1](../verilog/01_switches.md#part-5-build-it-and-load-it).

Your drawing has 20 gates. In the chip, they fit into **4** small tables (LUTs) out of 14,400. Vivado does not build your gates one by one. It builds something that gives the same answers.

## What you should see

- SW0 to SW3 are the first number: worth 1, 2, 4, 8.
- SW4 to SW7 are the second number: also 1, 2, 4, 8.
- LD0 to LD4 are the sum: worth 1, 2, 4, 8, 16.

| First number | Second number | Lights | Sum |
|---|---|---|---|
| 3 (SW0, SW1) | 5 (SW4, SW6) | LD3 | 8 |
| 9 (SW0, SW3) | 10 (SW5, SW7) | LD4, LD1, LD0 | 19 |
| 15 (SW0 to SW3) | 15 (SW4 to SW7) | LD4, LD3, LD2, LD1 | 30 |

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## What Vivado makes of it

Open `system.v` in **Sources**. Each block has become a module, and the five gates are in there four times. The last line of the circuit joins the answer:

```verilog
assign sum = {add_3_carry_out, add_3_sum, add_2_sum, add_1_sum, add_0_sum};
```

!!! warning "Copies are really copies"
    The four blocks do not know each other. If you find a mistake in `add_0` and repair it, the other three still have it. In Verilog you write the module **once** and use it four times, so one repair helps everywhere ([V3](../verilog/03_adder.md)). That is a strong reason to write what you need many times, and to draw how the parts belong together.

## How long does a carry take?

For 15 + 1, the first adder makes a carry, the second needs it, makes the next one, and so on. It runs through all four, like falling dominoes. The more bits, the longer it takes. This is one reason why chips cannot run as fast as you like. Real FPGAs have special fast wires only for carries, and Vivado uses them when you write `a + b`.

## Now try this

1. **Subtract!** a - b is a + (not b) + 1. You need four **not** gates, and the constant becomes 1.
2. Make it five bits. How many clicks is it now?
3. Pack the whole adder into one block `add4`, and use two of them for 8 bits. Boxes in boxes.

## If something goes wrong

| What you see | Fix |
|---|---|
| The answer is always 1 too much | The constant is still 1 |
| Right for small numbers, wrong for large ones | A carry wire is missing, or goes to the wrong block |
| The lights are in a strange order | The order at **In0** to **In4**, or a slice with the wrong number |
| `a` from D1 in an error message about pins | The old pin file is still in the project |

## Read more (official)

- RealDigital: [IP Integrator](https://www.realdigital.org/doc/5d91d176541c7ce2639afe249e6783ea), about drawings with blocks

**Back to:** [D1: An adder from five gates](01_adder.md)

**Next:** [D3: A clock from finished blocks](03_clock.md)

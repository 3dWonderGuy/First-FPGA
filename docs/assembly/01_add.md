# A1: Add two numbers

**You will make:** four switches are one number, four more are a second one, and the LEDs show the sum. The program has only nine instructions.

**You will learn:** what a processor really does, one step at a time, and how to **watch** it in the debugger.

!!! note "Test status"
    On a rev D board, the processor added all 256 pairs of numbers, with 0 wrong. The numbers were put into the register with the debugger (2026-12-30). With real
    switches, the LEDs show the right sums too.

**You need:** the board on USB with **JP2 on JTAG**, and **Vitis**, the same program as for C. No Vivado.

!!! tip "First time?"
    Do [Set up assembly, click by click](00_setup.md) first. It shows every click with a picture, and at its end you have this project.

## The idea

When you write C, a program called the compiler translates it into **instructions**. The processor knows only those. Each one does a very small thing: read a number, add two numbers, jump to another
place.

**Assembly** is these instructions, written in words. One line is one instruction. There is nothing hidden.

| | What it knows |
|---|---|
| **Memory** | Billions of places, each with an address. The processor cannot calculate there |
| **Registers** | Only 16 places inside the processor, called `r0` to `r15`. **Every calculation happens here** |

So every program does the same three things again and again:

```mermaid
flowchart LR
    a["ldr: bring a number<br>into a register"] --> b["and, lsr, add:<br>calculate"] --> c["str: put the<br>result back"] --> a
```

Our switches and LEDs also have addresses, thanks to the starter circuit. So reading a switch is the same as reading memory.

## The code

```armasm
--8<-- "examples/a01_add/main.S"
```

Everything after `@` is a comment. Words with a colon, like `loop:`, are **labels**: names for a place in the program. Lines with a dot, like `.equ`, are not instructions. They tell the
assembler something.

| Instruction | Say it like this |
|---|---|
| `ldr r4, =SWITCHES` | Put this large number into r4 |
| `ldr r0, [r4]` | Go to the **address** in r4, and bring what is there into r0 |
| `and r1, r0, #0b1111` | r1 = r0, but keep only the four lowest bits |
| `lsr r2, r0, #4` | r2 = r0, moved 4 places to the right |
| `add r3, r1, r2` | r3 = r1 + r2 |
| `str r3, [r5]` | Put r3 to the **address** in r5 |
| `b loop` | Go on at `loop` |

- **The result comes first.** `add r3, r1, r2` is `r3 = r1 + r2`. Only `str` is the other way round.
- **Square brackets mean "at this address".** `r4` is a number. `[r4]` is what lives there. In C this is the star in `*pointer`.
- **Why `and` and `lsr`?** All switches come as one number. If it is `0101 0011`, then `and` keeps `0011` (3). `lsr` pushes the left part to the right, and you get `0101` (5).

## Part 1: Make the project

If you come from [the setup page](00_setup.md), you have it already. Go on with Part 2.

Otherwise, open **Vitis** with your workspace `~/fpga/my_assembly`, and do [Part 2 of the setup page](00_setup.md#part-2-for-each-new-program) with these values:

| Box | Value |
|---|---|
| Name | `my_add` |
| Platform | `starter_platform` |
| Source file | `~/fpga/a01_add/main.S` |

Click **Build**.

## Part 2: Watch it think

Do not click Run yet. Click **Debug**, just below it:

![Debug is below Run](img/a1_flow.png)

The program is loaded, but it stops **before** the first instruction. You see your own lines again, with the address of each one. The yellow line is the one that comes next.

1. On the right edge, click the icon with the small **0101** (its name is **Register Inspector**).
2. Put up some switches, for example **SW0, SW1** (that is 3) and **SW4, SW6** (that is 5).
3. Click **Step Over**, the curved arrow at the top left. One click is one instruction.

After two steps, `r4` and `r5` hold the two addresses. The register that has just changed is highlighted:

![r4 and r5 hold the addresses, and the next instruction reads the switches](img/a1_start.png)

Go on until you are at `b`:

![r0 is 53, r1 is 3, r2 is 5, and r3 is 8](img/a1_end.png)

Now look at the registers. The numbers are hexadecimal, so each digit is four bits:

| Register | Value | What happened |
|---|---|---|
| `r0` | `53` | All switches in one number |
| `r1` | `3` | `and` kept the right digit |
| `r2` | `5` | `lsr` and `and` made the left digit |
| `r3` | `8` | 3 + 5 |

**You can also change a register.** Double-click the value of `r0` just after the `ldr`, type another number, press Enter, and go on. The processor cannot tell the difference. This is how the 256
sums were tested.

## Part 3: Let it run

Click **Continue**, the arrow with a line on its left. Now it goes round the loop millions of times a second.

- **SW0 to SW3** are the first number, **SW4 to SW7** the second one.
- **LD0 to LD4** show the sum in binary. 15 + 15 = 30 is `11110`.

To stop, click the red square. This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## The same thing three times

You have now made this adder in two ways, and you can guess the third:

| | How it adds | How fast |
|---|---|---|
| [Verilog, V3](../verilog/03_adder.md) | Four small circuits that are **always** adding | The result follows the switches at once |
| Assembly | One instruction after another, seven in each round | Once in each round |
| C | `leds = (sw & 15) + ((sw >> 4) & 15);` | The compiler makes about the same instructions from it |

A processor has only a few adders, but it can use them for anything, one after another. That is the whole difference between hardware and software.

## Now try this

1. Subtract instead: `sub r3, r1, r2`. What do the LEDs show for 3 - 5? Look at `r3` in the debugger. It is the same trick as `~x + 1` in V3.
2. Multiply: `mul r3, r1, r2`. How large can the result get, and are there enough LEDs?
3. Show the larger digit first: exchange the two numbers without using a new register. (Hint: `eor` three times.)
4. Use SW8 to turn all LEDs on. You need a decision for that, which is the next guide.

## If something goes wrong

| What you see | Fix |
|---|---|
| `undefined reference to main` | `.global main` is missing, or the file is not in the project |
| The file is not translated | Choose it when you make the project, see [the setup page](00_setup.md#12-add-the-assembly-file) |
| `invalid constant` | A number is too large for `mov`. Use `ldr r0, =number` |
| Nothing happens after `ldr r0, [r4]` | The circuit is not loaded, so nobody answers at that address. Choose `starter_platform` |
| The step buttons are grey | The program is running. Click **Pause** |

## Read more (official)

- RealDigital: [ARM assembly instructions for a first project](https://www.realdigital.org/doc/ad2f32256366a7f6a39dde0113e5e665)
- RealDigital: [The processor from a programmer's view, part 1](https://www.realdigital.org/downloads/b7aecdea54a09e49bc7a605ff910a004.pdf) and [part 2](https://www.realdigital.org/downloads/550e609b0c1b3ea2b1307b055c5ababa.pdf) (PDF)
- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)

**Next:** [A2: Decide and repeat](02_count.md)

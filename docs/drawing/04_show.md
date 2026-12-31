# D4: A light show from memory

**You will make:** a light show with 64 pictures. A C program writes it into a memory in the FPGA, and a drawn circuit plays it, even when the processor does nothing.

**You will learn:** what a memory with two doors is, how a counter becomes an address, and why processors have helpers.

![The new part of the drawing](img/d4_show.png)

!!! note "Test status"
    On a rev D board, all four shows were written into the memory and read back, with 0 wrong (2026-12-30).
    The lights move, and the buttons change the show.

**You need:** the board on USB with **JP2 on JTAG**, and the starter project. Do [D3](03_clock.md) first, and know a little C from [C5](../c/05_timer.md).

## The idea: a music box

In a music box, a cylinder with pins turns, and the pins play the tune. You need somebody to make the cylinder, but not to play it.

| Music box | Here |
|---|---|
| The cylinder with pins | A memory with 64 pictures for the ten lights |
| The spring that turns it | A counter |
| The person who sets the pins | The C program |

Until now, the processor had to do something for each change of a light. If it is busy, the lights stand still. Here it writes the whole show **once**, and is free.

Your computer does the same: it writes a picture or a sound into a memory, and other hardware plays it. That is how music goes on while a program is busy.

## A memory with two doors

The FPGA has 50 memory blocks (**block RAM**) inside. The special thing: each has **two doors**, A and B. Both work at the same moment, and they do not disturb each other.

```mermaid
flowchart LR
    C[C program] --> D["show_door (AXI)"]
    D -- door A: write --> M[(show_memory)]
    P[player: counter] --> S[step: top 6 bits]
    S --> A[address]
    A -- door B: read --> M
    M --> L[lights: 10 bits] --> LED[LD0 to LD9]
```

- **Door A** belongs to the processor. The block **AXI BRAM Controller** makes it look like normal memory for C.
- **Door B** belongs to your circuit.

## From counting to an address

The counter `player` has 29 bits and counts with 100 MHz. That is much too fast to see. So `step` takes only the top six bits, 28 to 23. They change every 2²³ ticks, about 12 times a second, and count from 0 to 63. This is one number for each picture.

The memory wants an address, and here is the trap: **addresses count bytes, but one picture is 4 bytes**. Picture 0 is at address 0, picture 1 at 4, picture 2 at 8. So we need step x 4.

In binary, x 4 means two zeros at the end. So we do not calculate. We only put wires together:

| Bits of the address | Come from |
|---|---|
| 1 to 0 | `zero_2`: two zeros |
| 7 to 2 | `step` |
| 31 to 8 | `zero_24`: the rest is 0 |

## Part 1: The memory

1. Open your starter project, **File > Project > Save As**, name `my_show`. **Open Block Design**.
2. Click **+** and add **AXI BRAM Controller**. In its settings, set **Number of BRAM interfaces** to 1. Name it `show_door`. C finds it by this name.
3. **Run Connection Automation**, and tick only **S_AXI** of `show_door`. If Vivado has also offered a memory, leave that box empty.
4. Add **Block Memory Generator**, name it `show_memory`. In its settings, choose **True Dual Port RAM**. Without that, it has only one door.

    ![The settings of the memory](img/d4_memory.png)

5. Drag from **BRAM_PORTA** of `show_door` to **BRAM_PORTA** of `show_memory`.

## Part 2: The player

Add these blocks. You know all of them from D1 to D3:

| Name | Block | Settings |
|---|---|---|
| `player` | Binary Counter | Output Width 29 |
| `step` | Inline Slice | Din Width 29, From 28, Down To 23 |
| `address` | Inline Concat | 3 ports with 2, 6 and 24 bits |
| `lights` | Inline Slice | Din Width 32, From 9, Down To 0 |
| `zero_2`, `zero_24`, `zero_4`, `zero_32` | Inline Constant | 2, 24, 4 and 32 bits, value **0** |
| `yes` | Inline Constant | 1 bit, value 1 |
| `no` | Inline Constant | 1 bit, value 0 |

Click the **+** at **BRAM_PORTB** of `show_memory` to see its single pins. Then draw:

| From | To | Why |
|---|---|---|
| `ps` FCLK_CLK0 | `player` CLK, and **clkb** | The same clock for everybody |
| `player` Q | `step` Din | |
| `zero_2`, `step`, `zero_24` | `address` In0, In1, In2 | The address, as in the table above |
| `address` dout | **addrb** | Which picture? |
| `yes` | **enb** | The door is always open |
| `no` | **rstb** | Never reset |
| `zero_4` | **web** | Never write: this door only reads |
| `zero_32` | **dinb** | So nothing to write either |
| **doutb** | `lights` Din | The picture |

At last the lights: click the old wire between `gpio_led` and the port `led`, and press **Delete**. Then drag from `lights` Dout to `led`.

!!! warning "Forbidden names, again"
    `time` and `on` are words in Verilog or VHDL, and Vivado refuses them as names. That is why the blocks are called `player` and `yes`.

Vivado gives a warning like `The connection to interface pin ... is being overridden` for each pin of door B. It only says that you connect the pins one by one and not as a bundle. This is what we want.

## Part 3: The address for C

Open the tab **Address Editor**:

![The addresses](img/d4_address.png)

`show_door` is at `0x4000_0000`, with 8K. If it stands under **Unassigned**, right-click it and choose **Assign**.

Then **F6**, **Ctrl+S**, **Generate Bitstream**, and **File > Export > Export Hardware** with **Include bitstream**. The WNS is 3.3 ns, and the memory takes 2 of the 50 memory blocks.

!!! tip "The quick way"
    `draw_show.tcl` in `~/fpga/d4_show` draws Part 1 and 2 into a copy of the starter project.

## Part 4: The program

In Vitis, make a platform `show_platform` from the new `.xsa`, with **standalone_stdin** and **standalone_stdout** set to `ps7_uart_1`. Then an application `my_show` with this file:

```c
--8<-- "examples/d4_show/main.c"
```

- **`Xil_Out32(SHOW + 4 * i, ...)`** writes picture i. Here is the 4 again: 4 bytes for each picture.
- **`write_show`** also reads everything back. This is a good habit with new hardware: if a wire is wrong, you know it at once.
- After that, the program only looks at the buttons. No line in it moves a light.

## What you should see

One light runs up and down, although nobody tells it to. After 64 pictures, about five seconds, the show begins again, so the light jumps from the end to the start.
The buttons change the show:

| Button | Show |
|---|---|
| BTN0 | One light runs up and down |
| BTN1 | A bar grows and shrinks |
| BTN2 | Counts in binary |
| BTN3 | Sparkles, new ones each time |

**Now the interesting part:** stop the program in Vitis with the red square. The processor stands still. The lights go on.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## You have finished the drawing series

| Guide | New idea |
|---|---|
| [D1](01_adder.md) | Gates and wires |
| [D2](02_adder4.md) | Boxes in boxes, splitting and joining bundles |
| [D3](03_clock.md) | Finished blocks, one clock with enables |
| D4 | Memory, and work without the processor |

With these four you can read nearly every block design that you find on the internet.

## Now try this

1. **Faster or slower:** which bits must `step` take for a show that is twice as fast?
2. **No jump:** one run up and down takes 18 pictures, and 64 is not a multiple of 18. Change `picture` so that the end fits to the start.
3. Write your own show, for example your name in Morse code.
4. **Longer:** the memory has room for 2,048 pictures. What must change in `step` and `address`?
5. Let switches choose one of several shows that are all in the memory at once. Hint: use them as the upper bits of the address.

## If something goes wrong

| What you see | Fix |
|---|---|
| Every picture stays four times as long, and only 16 of them come | The two zeros at the end of the address are missing |
| `XPAR_SHOW_DOOR_BASEADDR` undeclared | The block has another name, or you did not export again |
| All lights stay dark | `yes` is 0, or **clkb** has no wire |
| The lights are right, but the program says "wrong" | A wire at **web** or **dinb**: door B is writing |
| The program stops at the first `Xil_Out32` | `show_door` has no address, or the old circuit is loaded |

## Read more (official)

- RealDigital: [IP Integrator](https://www.realdigital.org/doc/5d91d176541c7ce2639afe249e6783ea), about drawings with blocks
- In the settings window of the memory, **Documentation** opens the manual from AMD

**Back to:** [D3: A clock from finished blocks](03_clock.md)

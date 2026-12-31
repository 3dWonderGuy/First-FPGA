# A3: Functions and the stack

**You will make:** all twelve switches together are one number from 0 to 4095. It appears in decimal on the display, and as a message on your computer.

**You will learn:** how a function finds its way back, what the **stack** is, and how to use C functions from assembly.

!!! note "Test status"
    On a rev D board, the processor called `to_digits` for all numbers from 0 to 9999: 0 wrong, and no register of the caller was changed. Seven numbers, put in with the
    debugger, were right on the display and in the message (2026-12-30). It also works with the real
    switches, up to 4095.

**You need:** the board on USB with **JP2 on JTAG**, and **Vitis** with your workspace from [the setup page](00_setup.md). Do [A2](02_count.md) first.

## The idea

You want to use the same lines from several places. Jumping there is easy: `b`. But how does the processor know **where to go back to**?

It must remember that before it jumps. There is an instruction for this: **`bl`**, branch with link. It does two things:

1. It puts the address of the next line into the register **`lr`** (link register).
2. It jumps.

At its end, the function jumps to the address in `lr`: **`bx lr`**.

### One problem: a function that calls another one

There is only one `lr`. The second `bl` writes over it, and the first way back is lost.

The solution is a place in memory where you can put things and take them back: the **stack**. Think of a pile of plates. You put a plate on top, and you take the top one first.

| Instruction | What it does |
|---|---|
| `push {r4, r5, r6, lr}` | Puts four registers onto the pile |
| `pop {r4, r5, r6, pc}` | Takes them off again |

The register **`sp`** (stack pointer) knows where the top is. The pile grows **downwards**, to smaller addresses.

**A nice trick:** `pop` puts the saved `lr` straight into **`pc`**. This register always holds the address of the next instruction. So whoever writes to it, jumps. Taking back the registers and returning
are one instruction.

## The rules that everybody follows

Your functions work together with C only if both follow the same rules:

| Registers | Rule |
|---|---|
| `r0` to `r3` | The numbers for the function go in here, in this order. **The answer comes back in `r0`** |
| `r0` to `r3`, `r12`, `lr` | A function **may change** them. After a `bl`, do not trust them |
| `r4` to `r11`, `sp` | A function **must give them back** as they were |

That is why `main` keeps its addresses in `r4` and `r5`, and why `to_digits` begins with `push`.

One more rule: push an **even** number of registers. Some C functions need this.

## The code

```armasm
--8<-- "examples/a03_functions/main.S"
```

- **`divide_by_ten`** calls nobody and uses only r0 and r1. So it needs no stack, and `bx lr` is enough.
- **It gives back two answers**, in r0 and r1. C could not do that so easily.
- **`orr r4, r4, r1, lsl r5`** moves r1 to the left **and** puts it into r4, in one instruction. This is something special in ARM processors.
- **`xil_printf` and `usleep`** are C functions. For assembly, they are only labels to jump to. `r0` is the address of the text, and `r1` is the number for `%d`.

**Is counting how often 10 fits not slow?** For 4095, the loop runs 409 times. That takes a few millionths of a second. The C compiler has a cleverer way, and you will see it in the next guide.

## Part 1: Make the project

In Vitis, do [Part 2 of the setup page](00_setup.md#part-2-for-each-new-program) with these values:

| Box | Value |
|---|---|
| Name | `my_functions` |
| Platform | `starter_platform` |
| Source file | `~/fpga/a03_functions/main.S` |

Click **Build**, then **Run**. For the messages, open the serial monitor as in [C2](../c/02_keyboard.md).

## Part 2: Look at the stack

1. Stop the program and click **Debug**.
2. Put a breakpoint at `bl to_digits`, as in [A2](02_count.md#part-2-stop-where-it-gets-interesting), and click **Continue**.
3. Now click **Step Into**, the straight arrow down. Step **Over** would do the whole function at once, and Step **Into** goes inside.
4. Click **Step Into** once more, for the `push`.
5. In the **Register Inspector**, scroll down to `sp` and `lr`:

    ![sp has become smaller, and lr holds the way back](img/a3_registers.png)

    `lr` is `1004d0`. Look for this address on the left: it is the line right after `bl to_digits`.

6. Click the icon above it, the **Memory Inspector**. Type the value of `sp` with `0x` in front into **Offset**, and `16` into **Length**. Click **Go**.

    ![The four numbers on the stack](img/a3_stack.png)

There is your pile of plates:

| On the stack | It is |
|---|---|
| `41210000` | r4: the address of the switches |
| `41220000` | r5: the address of the display |
| `00000000` | r6: the number |
| `001004d0` | lr: the way back |

Go on to `pop`, and watch how everything returns to its place.

## What you should see

- **SW0** counts as 1, SW1 as 2, SW2 as 4, and so on. **SW11** counts as 2048.
- The display shows the sum in decimal. With all twelve up, it is `4095`.
- With each change, your computer gets a message: `The switches say 1234`.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. **Break it on purpose:** remove `lr` from `push` and write `pop {r4, r5, r6}` and `bx lr`. Where does the program go? Follow it in the debugger.
2. Write `multiply_by_ten` with only shifts and an addition: 10 = 8 + 2.
3. Hide the zeros in front: bits 20 to 23 of the display switch digits off.
4. **A function that calls itself:** 5! = 5 x 4 x 3 x 2 x 1. Look at the stack while it runs.

## If something goes wrong

| What you see | Fix |
|---|---|
| The program jumps around for ever | `lr` was not saved, although the function uses `bl` |
| It crashes at the end of a function | `push` and `pop` do not have the same registers |
| A number changes after `xil_printf` | It was in r0 to r3. Put it into r4 to r11 |
| `undefined reference` | A name is wrong, or `.global` is missing |

## Read more (official)

- RealDigital: [ARM assembly instructions for a first project](https://www.realdigital.org/doc/ad2f32256366a7f6a39dde0113e5e665)
- RealDigital: [The processor from a programmer's view, part 1](https://www.realdigital.org/downloads/b7aecdea54a09e49bc7a605ff910a004.pdf) and [part 2](https://www.realdigital.org/downloads/550e609b0c1b3ea2b1307b055c5ababa.pdf) (PDF)
- RealDigital: [Processor modes](https://www.realdigital.org/doc/6f6b0326edcd76735fc5f7a94637ea41), why there are several stacks

**Next:** [A4: A race against the compiler](04_compiler.md)

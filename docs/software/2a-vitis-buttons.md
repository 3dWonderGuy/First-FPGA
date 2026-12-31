# Part II a: Vitis, button by button

[Part II](2-vitis.md) showed the areas of the window. This page is for looking things up: what a button does, **why** it exists, and whether you need it. Everything here is the same for C and for [assembly](../assembly/00_setup.md).

!!! tip "Find any window"
    **View** at the top lists every window by name. If something is gone, look there first. **Ctrl+Shift+P** opens a box where you can type what you want to do.

## The icons on the left

![The icons on the left](img/u_left.png)

From top to bottom:

| Icon | Name | You need it |
|---|---|---|
| House | **Vitis Explorer**: your projects | **Always** |
| Magnifier | **Search** in all files | Now and then |
| Branches | **Source Control**: git | If you use git |
| Bug | **Debug**: running programs | **To stop a program** |
| Squares | **Extensions** | No |
| Small jar | **Examples** from AMD | To look around |
| Book | **Libraries** | No |
| Line chart | **Analysis** | No, for other chips |
| Kite | **Zephyr IDE** | No, a different operating system |
| Gear (bottom) | Settings of Vitis, such as the size of letters | Rarely |

## The icons on the right

![The icons on the right](img/u_right.png)

These are windows for looking into a **stopped** program:

| Icon | Name | Shows |
|---|---|---|
| Small tree | **Outline** | The functions in your file. Click one to jump there |
| **0x** | **Memory Inspector** | What is at an address. Also LEDs and switches! |
| Stars | **HLS Directives** | Not for us |
| **0101** | **Register Inspector** | The 16 registers, as in [A1](../assembly/01_add.md) |
| Clock | **TCF Profiler** | Where your program spends its time |

## FLOW: the buttons you use most

![The FLOW buttons](img/u_flow.png)

| Button | What really happens |
|---|---|
| **Component** | Chooses the project for all the buttons below. **Look here first, every time** |
| **Build** | The compiler turns your files into instructions. The result is one file that ends with `.elf` |
| **Run** | Loads the circuit, prepares the processor, loads the `.elf`, and starts it |
| **Debug** | The same, but it stops at the first line of `main` and waits for you |
| **Create Boot Image** | Packs circuit and program into `BOOT.bin`, for [keeping it](../store/index.md) |

A green check at **Build** belongs to the **last** build. If you change the code afterwards, build again.

## What does Run know that I do not?

Move the mouse to **Run**, and a small gear appears. Click it:

![The settings behind Run](img/u_run.png)

You never have to change this page. But it answers a question that many people have: **how does the circuit get onto the board, if I only write C?**

| Line | Why |
|---|---|
| **Bitstream File** | The **circuit**. Vitis took it from your platform. So Run loads the circuit first, each time |
| **Initialization file** (`ps7_init.tcl`) | After power-on, the processor does not even know its own memory. This file switches on clocks, memory and pins, with the values from the [ZYNQ block](4-zynq-block.md) |
| **Reset Entire System** | Begins from a clean state, so that the last program cannot disturb this one |
| **Device: Auto Detect** | Finds your board by itself |

**That is why you do not need Vivado's Program Device when you use Vitis.** And it explains a common surprise: you change the circuit in Vivado, click Run in Vitis, and the **old** circuit comes. Vitis still has the old file. Export the hardware again, then open the platform, click **Switch / re-read XSA**, and build.

*And from flash?* There is no laptop to do these steps then. A small program called the **FSBL** does the same work. That is why it must be the first part of a boot image.

## The Vitis menu

![The Vitis menu](img/u_menu.png)

| Line | Use |
|---|---|
| **Program Flash...** | Writes `BOOT.bin` into the board, so it stays after power-off |
| **Serial Monitor** | Shows what your program prints |
| **Create Boot Image** | As in FLOW, but you choose the files yourself |
| **Program Device...** | Loads only a circuit |
| **XSDB Console** | Commands for the board, typed by hand |
| **Target Connections...** | For a board on another computer |
| **PS Trace**, **Create CDO**, **... Repositories** | Not for us |

## The debugger

This is the most useful part of Vitis, and most beginners never open it. **Why use it?** With `xil_printf`, you see only what you thought of printing. In the debugger, you can look at everything, and change it.

![The debug buttons](img/u_debug.png)

The row of blue buttons, from left to right:

| Button | Does | Use it when |
|---|---|---|
| **Continue** | Runs on, until the next breakpoint | |
| **Pause** | Stops wherever it is now | "Is my program stuck? **Where?**" |
| **Step Over** | One line. A function in it runs as a whole | Most of the time |
| **Step Into** | Goes **into** the function | You do not trust the function |
| **Step Out** | Runs to the end of this function | You went in by mistake |
| **Restart** | From the beginning | |
| **Stop** (red) | Ends it, and lets go of the board | **Before the next Run** |

The boxes below:

| Box | Shows |
|---|---|
| **CALL STACK** | Who called whom. The top line is where you are |
| **VARIABLES** | All variables of this function, with their values. Double-click one to change it |
| **WATCH** | Only what you type there, for example `count + 1` |
| **BREAKPOINTS** | All your stops. Untick one to switch it off for a while |

### Breakpoints

Click to the left of a line number, and a **red dot** appears. The program stops **before** this line.

!!! warning "The other half goes on"
    A breakpoint stops the **processor**. The FPGA does not stop: counters count, and the display stays on. In [D4](../drawing/04_show.md), the light show goes on without the program.

**A variable says `<optimized out>`, or the steps jump up and down?** The compiler has changed the order of your code to make it faster, and some variables live only in a register or not at all. Write `volatile` in front of the variable while you search.

### Look at the LEDs in memory

A nice experiment with the **Memory Inspector** (not yet tried on the board for this page): stop a program that uses the starter circuit, type the address `0x41210000`, and click **Go**. These are the switches. Move one, click **Go** again, and the number changes. To the processor, the switches **are** memory.

## Read an error message

Errors look worse than they are. These are real ones from the program of [C8](../c/08_switches.md), with one small mistake each:

**1. A forgotten semicolon**

```text
main.c:30:39: error: expected ';' before 'XGpio_Initialize'
```

`30:39` means line 30, column 39: this is where the `;` is missing. The name after **before** is the next word in your file, often on the next line. Nothing is wrong with that word.

**2. A misspelled function**

```text
main.c:54:9: warning: implicit declaration of function 'uslep'; did you mean 'usleep'?
main.c: undefined reference to `uslep'
```

First only a **warning**: "I do not know this name, but I go on." Then the **linker**, which puts all the parts together, does not find it anywhere. It even tells you the right name. Read warnings!

**3. No `main`**

```text
xil-crt0.S:121: undefined reference to `main'
```

This looks like a mistake in a file you have never seen. It is not. `xil-crt0.S` is the small program that runs before yours and calls `main`. It did not find one. Either the name is misspelled, or your file does not belong to the project.

| The message says | Kind | Look for |
|---|---|---|
| `error:` with a line number | The compiler does not understand your text | A typing mistake in this line. If it looks right, look at the line before |
| `undefined reference to` | The linker misses a part | A misspelled name, a missing file or a missing library |
| `multiple definition of` | The linker found a part twice | Two files with `main` in one project |

**Always begin with the first message.** One mistake often causes ten more.

## Read more (official)

- RealDigital: [Creating a new Vitis project](https://www.realdigital.org/doc/1ea17599778722bbec279c5d2a61e9a8)
- RealDigital: [Combined ARM and FPGA projects](https://www.realdigital.org/doc/bbb1271b5a05c6370d7c3849f61faf95)

Next: [Part III: The Vivado window](3-vivado.md)

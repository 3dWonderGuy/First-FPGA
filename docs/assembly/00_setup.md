# Set up assembly, click by click

**You write assembly in Vitis.** It is the same program that you use for C. There is no extra program to install, and you do not need Vivado.

**You will make:** a folder for your assembly programs, with the first one in it, running on the board. After this page, you only repeat Part 2 for each new program.

!!! note "Test status"
    Made from an empty folder in Vitis 2026.1, up to a finished build (2026-12-31). The program was reported to work, but **Run** from this new folder was not watched or measured. The same program from [A1](01_add.md) is tested on a rev D board.

## Which program does what?

| | Vivado | Vitis |
|---|---|---|
| You make | The **circuit** in the FPGA | The **program** for the processor |
| Languages | Verilog, drawings | **C and assembly** |
| Files end with | `.v` | `.c` and **`.S`** |
| For this page | Already done: the [starter circuit](../starter/README.md) | **Everything happens here** |

**How does Vitis know that a file is assembly?** Only from its name. A file with `.c` goes to the C compiler. A file with `.S` goes to the assembler. There is no button and no setting for it.

**Why a capital S?** A small `.s` works too, but then lines such as `#include` and `#define` are not allowed. With `.S` they are, so always use `.S`.

## What you need

| What | Where it is on your laptop |
|---|---|
| The starter circuit | `~/fpga/starter_gui/system_wrapper.xsa` |
| The first program | `~/fpga/a01_add/main.S` |
| An empty folder for your work | Make it yourself: `~/fpga/my_assembly` |

If you do not have the first two: the circuit comes from [the starter circuit](../starter/README.md), and the program is in the repository in `examples/a01_add`.

Vivado and Vitis are on the T7 drive, so connect it first.

## Part 1: Once only, the workspace and the platform

### 1. Open Vitis

Press the Windows key, type `Vitis`, and choose **Vitis 2026.1**. If there is no icon, use a terminal:

```bash
/mnt/t7/Xilinx/2026.1/Vitis/bin/vitis
```

### 2. Choose your folder

Click **Set Workspace** and choose your empty folder `my_assembly`.

![Set Workspace](img/s_01.png)

A **workspace** is only a folder where Vitis keeps your projects.

### 3. Start a platform

On the Welcome page, under **Embedded Development**, click **New Platform Component**.

![New Platform Component](img/s_02.png)

**Why do you need a platform?** Your program writes to addresses such as `0x41200000`. The platform tells Vitis which circuit is behind them, and which processor will run your instructions.

### 4. Name it

Type `starter_platform` and click **Next**.

![The name](img/s_03.png)

### 5. Choose the circuit

Click **Browse** and choose `system_wrapper.xsa` from `~/fpga/starter_gui`. Then **Next**, and wait some seconds.

![The circuit file](img/s_04.png)

### 6. Choose the processor

Nothing to change: `standalone` and `ps7_cortexa9_0`. Click **Next**, then **Finish**.

![The processor](img/s_05.png)

`standalone` means: no Windows and no Linux on the board. Your program has the processor for itself.

### 7. Send text to the USB cable

Your programs A3 and A4 send messages to your computer. For that, open in the middle list:

**standalone_ps7_cortexa9_0 > Board Support Package > standalone**

Change **standalone_stdin** and **standalone_stdout** to `ps7_uart_1`. After the first one, wait until the small circle is gone.

![Both on ps7_uart_1](img/s_06.png)

### 8. Build the platform

At the bottom left, click **Build**. After about half a minute, a green check appears.

![The green check](img/s_07.png)

You never have to repeat Part 1, unless you change the circuit.

## Part 2: For each new program

### 9. Start a program

**File > New Component > Application**

![File, New Component, Application](img/s_08.png)

### 10. Name it

Type `my_add` and click **Next**.

![The name of the program](img/s_09.png)

### 11. Choose the platform

Click the line with the **green icon**, then **Next**. The list may be empty for some seconds. If it stays empty, step 8 is missing.

![Choose starter_platform](img/s_10.png)

On the next page, **Domain**, there is nothing to change. Click **Next**.

### 12. Add the assembly file

**This is the only step that is different from C.** Click the small page with the **+**, and choose `~/fpga/a01_add/main.S`. Then **Next** and **Finish**.

![The file main.S](img/s_11.png)

Leave **Copy sources to component** ticked. Then you change your own copy, and the original stays as it is.

### 13. Look at your program

On the left, open **my_add**, then **Sources**, and double-click **main.S**.

![main.S is open](img/s_13.png)

**Here you write assembly.** It is a normal text file. Change it, and save with Ctrl+S.

### 14. Build it

At the bottom left, look at **Component**: it must say `my_add`. Click **Build**.

The first time, Vitis asks if it should also build the platform. Keep the choice and click **Save in Workspace Preference**.

![The question](img/s_12.png)

Then look at the text at the bottom:

![Building ASM object](img/s_14.png)

**`Building ASM object ... main.S`**: ASM is short for assembly. This line proves that the assembler has worked, and not the C compiler.

### 15. Run it

1. Put **JP2 on JTAG**, connect USB, and switch the board on.
2. Click **Run**.
3. Put up **SW0**, **SW1** (3) and **SW4**, **SW6** (5). The LEDs show 8: only **LD3** is on.

Do you see this message instead?

![No board found](img/s_15.png)

It is long, but it says one thing: **the board does not answer.** Check the switch, the cable and JP2, then click **Run** again.

## Write your own from nothing

You do not need my files:

1. Make a folder, for example `~/fpga/my_first`.
2. In it, make a text file `main.S` with any text editor, and write your program.
3. Do Part 2, and choose **your** file in step 12.

!!! warning "Do not create the file later in Vitis"
    If you add an assembly file to the folder `src` afterwards, Vitis shows it on the left, but **does not build it**. C files are found there by themselves, assembly files are not. You get `undefined reference to main`. A file from step 12 is on the list of files to build, and works.
    The list is in the file **UserConfig.cmake** (the link is on the settings page of `my_add`), under the name `USER_COMPILE_SOURCES`.

This is the smallest program that does something. It turns LD0 on:

```armasm
--8<-- "examples/a00_smallest/main.S"
```

| Line | Why |
|---|---|
| `.syntax unified` | Use the modern way of writing ARM instructions |
| `.arm` | Use the full instructions of 32 bits |
| `.text` | What follows is program, not data |
| `.global main` | Others may see the name `main`. **Without it, nobody can start your program** |
| `main:` | The program begins here |
| `b stop` | Stay here for ever. Without it, the processor would run on into whatever comes next |

## The files for the other guides

Use Part 2 again, with these values:

| Guide | Name | File |
|---|---|---|
| [A1](01_add.md) | `my_add` | `~/fpga/a01_add/main.S` |
| [A2](02_count.md) | `my_count` | `~/fpga/a02_count/main.S` |
| [A3](03_functions.md) | `my_functions` | `~/fpga/a03_functions/main.S` |
| [A4](04_compiler.md) | `my_race` | `main.c` **and** `digits.S` from `~/fpga/a04_race` |

## If something goes wrong

| What you see | Fix |
|---|---|
| `undefined reference to main` | The file was not added in step 12, or it has no `.global main` |
| Many errors like `unknown type name` | Assembly in a file that ends with `.c` |
| **Build** builds the wrong thing | Look at **Component** first |
| The program runs, but no LED reacts | The platform was made from another circuit |

## Read more (official)

- RealDigital: [ARM assembly instructions for a first project](https://www.realdigital.org/doc/ad2f32256366a7f6a39dde0113e5e665)
- RealDigital: [Creating a new Vitis project](https://www.realdigital.org/doc/1ea17599778722bbec279c5d2a61e9a8)

**Next:** [A1: Add two numbers](01_add.md). You have the project already, so begin there with **The code** and then **Part 2: Watch it think**.

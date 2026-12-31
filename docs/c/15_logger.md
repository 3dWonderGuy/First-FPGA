# C15: Temperature logger

**You will make:** the board writes the temperature to a file on an SD card every
5 seconds. Later you open the file on your computer as a spreadsheet.

**You will learn:** how a program saves files, and why you must close a file before you
pull out the card.

!!! note "Test status"
    Run on a rev D board on 2026-12-30: lines are saved exactly 5 seconds apart, and a second
    start made a new file. BTN0 closes the file, and a laptop reads it. We
    also lost power by accident in the middle of a log: every saved line was still there.

**You need:** a microSD card formatted as FAT32. The program adds files and does not change
the ones already there.

## The idea

A card is only a very long row of numbered blocks. It knows nothing about names or
folders. **FAT32** is an agreement about which blocks hold the list of names, and
which hold each file. Because your laptop follows the same agreement, it can read
what the board wrote.

You don't have to write that yourself. Vitis has a library for it, called **xilffs**.

## Part 1: Switch on the file library

Vitis leaves it out until you ask, to keep programs small.

1. In Vitis, open the workspace with your `starter_platform`.
2. Under **starter_platform > Settings**, click **vitis-comp.json**.
3. In the middle list, open **standalone_ps7_cortexa9_0** and click
   **Board Support Package**. (Not the one under `zynq_fsbl`: that belongs to the bootloader.)
4. Tick **xilffs**.

    ![xilffs ticked in the Board Support Package](img/sd_library.png)

5. Choose `starter_platform` as the Component and click **Build**.

## Part 2: The program

Use the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_logger` |
| Platform | `starter_platform` |
| Source file | `~/fpga/c15_logger/main.c` |

Put the card in the board and leave JP2 on **JTAG**. Then click **Run**.

```c
--8<-- "examples/c15_logger/main.c"
```

## What you should see

- The display shows the temperature, for example `29.2`.
- **LD0** blinks every 5 seconds, when a line is saved.
- **BTN0** stops the logger. When **LD9** turns on, you may take the card out.

On your computer, open `LOG00.CSV`. It looks like this:

```text
seconds,celsius
0,29.125
5,29.125
10,29.250
```

The date of the files is wrong (1 January 2010), because the program does not know what
day it is. The seconds are right.

Every start makes a new file: `LOG01.CSV`, `LOG02.CSV` and so on.

## Why it works

- **Why a comma between the numbers.** CSV means "comma-separated values". It is plain
  text, so any spreadsheet can open it, and so can you.
- **Why the file must be closed.** To save time, the library keeps some data in memory
  and writes it later. If the power goes off first, that part is lost. `f_sync` writes
  it now, so at worst you lose the last line. `f_close` finishes the job.
- **Why a new file each time.** `FA_CREATE_NEW` refuses a name that already exists. So
  a mistake cannot wipe an old log.
- **Why not `sleep(5)`.** Measuring and saving also take time, so each round would last a little
  more than 5 seconds, and after hours the log would be wrong. Looking at the clock keeps
  every line on time.
- **Why the names are so short.** In this setting the library uses the old 8.3 style: up to 8
  letters, a point, and 3 more.

## A real bug we had here

The first version wrote a line every **20** seconds, not 5. The library defines the timer
speed like this, without brackets:

```c
#define XSLEEPTIMER_FREQ  XPAR_CPU_CORE_CLOCK_FREQ_HZ/2
```

`#define` only pastes text. So `ticks / COUNTS_PER_SECOND` became `ticks / 666666687 / 2`:
divided by 2 when it should have been multiplied by 2. That is 4 times too small. Our own `TICKS_PER_SECOND` puts
brackets around it. **Always put brackets around a calculation in a `#define`**, and
check times with a real clock.

## A second bug: wrong by one degree

Our first log had this in it:

```text
70,30.875
75,30.000
80,31.125
```

The middle line should say about 31.0. The temperature travels as two bytes: whole
degrees, then decimals. We read the sensor twice in a row and compared:

| First reading | Second reading, 2 ms later |
|---|---|
| `1C 00` = 28.000 | `1D 00` = 29.000 |
| `1D C0` = 29.750 | `1C C0` = 28.750 |

After a pause, the first reading can have **old whole degrees with new decimals**. You only
notice when the temperature crosses a whole number. So the program reads twice and uses
the second.

**The lesson:** look at your data, not only at whether the program runs. One reading at a
time looked fine. The mistake only showed in a list.

## Now try this

1. Save every minute. Change one number.
2. Add a column with the thumbwheel's value.
3. Store the program in flash, so it logs without a laptop:
   [Keep a program after power-off](../store/index.md).

## If something goes wrong

The display shows **E** and a number:

| Code | Meaning | Fix |
|---|---|---|
| E01 | The card could not be read | Push the card in again, or try another one |
| E03 | No card found | Put the card in, then run the program again |
| E07 | No space, or too many files | Remove files from the card |
| E08 | LOG00 to LOG99 all exist | Move the old logs to your computer |
| E13 | The card is not FAT32 | Format it as FAT32. **This erases the card** |
| E99 | The temperature sensor did not start | Turn the board off and on |

| Build error | Fix |
|---|---|
| `ff.h: No such file` | xilffs is not ticked, or the platform was not built after it |
| `xtime_l.h: No such file` | Older examples use this name. Now it is `xiltimer.h` |

## Read more

- [FatFs, the library inside xilffs](https://elm-chan.org/fsw/ff/), with a page for each function
- [C3: Temperature](03_temperature.md), for the sensor and its official links

Next: [C16: Music](16_music.md)

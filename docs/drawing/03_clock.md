# D3: A clock from finished blocks

**You will make:** a clock that shows minutes and seconds on the number display. You can stop it and set it back to zero.

**You will learn:** how to use Vivado's ready-made counters, how one counter starts the next, and how to use your own Verilog block in a drawing.

![The left half](img/d3_left.png)
![The right half](img/d3_right.png)

!!! note "Test status"
    Drawn in Vivado 2026.1. In the simulator, with shortened seconds, the clock ran for more than an hour and was stopped more than 500 times, with 0 wrong (2026-12-30).
    On a rev D board, the clock counts on the display and SW0 stops it.

**You need:** only the board and Vivado. Do [D1](01_adder.md) and [D2](02_adder4.md) first. The display block is your own from [V6](../verilog/06_display.md).

## The idea

In D1 and D2, the answer was there as soon as the switches moved. A clock is different: it must **remember** what time it is. For that you need flip-flops, and a counter is a row of flip-flops that adds 1.

Look at a clock on paper. It has four digits, and each one is a small counter:

| Digit | Counts | Moves on when |
|---|---|---|
| `sec_1` | 0 to 9 | a second is over |
| `sec_10` | 0 to 5 | `sec_1` goes from 9 to 0 |
| `min_1` | 0 to 9 | the seconds go from 59 to 00 |
| `min_10` | 0 to 5 | the time goes from 9:59 to 10:00 |

And where does "a second is over" come from? From a fifth counter, `one_second`. The board's clock ticks 100 million times a second, so it counts from 0 to 99,999,999.

```mermaid
flowchart LR
    C[100 MHz] --> O["one_second"]
    O -- "full" --> S1[sec_1]
    S1 -- "9" --> S10[sec_10]
    S10 -- "5" --> M1[min_1]
    M1 -- "9" --> M10[min_10]
```

## Two ways to connect counters

It looks natural to use the output of one counter as the **clock** of the next. Do not do that. Every digit would then switch a little later than the one before, and Vivado cannot check the timing well.

Do it like this instead: **all counters get the same clock, and each has a gate that says "now you".** This gate goes to the pin **CE**, *clock enable*. The clock ticks all the time, but the counter only counts when CE is 1.

This is one of the most important rules for FPGAs: **one clock for everybody, and enables to decide who moves.**

## Part 1: The sheet

1. Make a new project `my_clock_drawing`, as in [D1](01_adder.md#part-1-the-sheet-of-paper).
2. Add from `~/fpga/d3_clock`: `display.v` and `digit_to_segments.v` as design sources, `pins.xdc` as constraints.
3. **Create Block Design**, name `system`.
4. Right-click and use **Create Port...** for these:

| Port | Direction | Type | Part on the board |
|---|---|---|---|
| `clk` | Input | **Clock**, 100 MHz | The clock |
| `reset` | Input | Other | BTN0 |
| `pause` | Input | Other | SW0 |
| `an` | Output, vector 3 to 0 | Other | Which digit is on |
| `seg` | Output, vector 6 to 0 | Other | The bars of a digit |
| `dp` | Output | Other | The dot |

## Part 2: A digit

Click **+**, type `binary`, and double-click **Binary Counter**. Open its settings. This is `sec_10`, which counts to 5:

![The Basic tab](img/d3_basic.png)

- **Output Width** 4: a digit needs 4 bits.
- **Restrict Count**: after the **Final Count Value**, it goes back to 0. Without this, 4 bits would count to 15.
- **Sync Threshold Output** gives a new pin, **THRESH0**. It is 1 while the counter is at the **Threshold Value**. So it says "I am at my last number".

![The Control tab](img/d3_control.png)

- **Clock Enable (CE)**: counts only when this pin is 1.
- **Synchronous Clear (SCLR)**: a 1 here sets it back to 0.

Make five of them:

| Name | Output Width | Final Count and Threshold |
|---|---|---|
| `one_second` | 27 | `5F5E0FF` |
| `sec_1` | 4 | `9` |
| `sec_10` | 4 | `5` |
| `min_1` | 4 | `9` |
| `min_10` | 4 | `5` |

!!! warning "These boxes want hex numbers"
    It says **(Hex)** next to the box, and it is easy to miss. `5F5E0FF` is 99,999,999. If you type 99999999, you get a much larger number. And why not 100,000,000? Counting from 0 to 99,999,999 is already 100 million steps.

Connect `clk` to every **CLK** and `reset` to every **SCLR**.

## Part 3: The gates that say "now you"

Take the gate block from D1 (**Inline Utility Vector Logic**, **C_SIZE** 1). You need one **not** named `run`, and four **and** gates:

| Gate | Inputs | Output to |
|---|---|---|
| `run` (not) | `pause` | CE of `one_second`, and `go_1` |
| `go_1` (and) | `run`, THRESH0 of `one_second` | CE of `sec_1`, and `go_2` |
| `go_2` (and) | `go_1`, THRESH0 of `sec_1` | CE of `sec_10`, and `go_3` |
| `go_3` (and) | `go_2`, THRESH0 of `sec_10` | CE of `min_1`, and `go_4` |
| `go_4` (and) | `go_3`, THRESH0 of `min_1` | CE of `min_10` |

Read `go_2` aloud: "a second is over **and** the ones are at 9". Then the tens move.

**Why is `go_1` needed?** Is THRESH0 of `one_second` not enough? Nearly always. But stop the clock at just the moment when `one_second` is full: it stands still there, and THRESH0 stays 1. Then `sec_1` would race on with 100 million digits a second. The chance is tiny, so you would perhaps see it once in a year and never understand it. The test in the simulator stops the clock on purpose at every possible moment, to find mistakes like this.

**Why must `go_3` look at `go_2` and not only at `sec_10`?** The tens are at 5 for ten whole seconds, from 50 to 59. The minute may only move at the end of them.

## Part 4: The display

1. Add **Inline Concat** with 4 ports, name `digits`. Connect **Q** of `sec_1` to In0, `sec_10` to In1, `min_1` to In2 and `min_10` to In3.
2. Right-click, **Add Module...**, and choose **display**. This is your own Verilog from V6, now as a block. Connect `digits` and `clk`, and lead **an** and **seg** to the ports.
3. Add **Inline Constant** with the value 1 and connect it to `dp`. A 1 means that the dot is off.

**Finished blocks and your own ones fit together.** The drawing does not care who made a block. That is what makes it so useful: a counter from AMD, gates by hand, and a display from you.

Then **Regenerate Layout**, **F6** and **Ctrl+S**. Make the wrapper and click **Generate Bitstream**. The WNS is 5 ns, so there is plenty of time, and the whole clock needs 48 LUTs and 77 flip-flops.

!!! tip "The quick way"
    `draw_clock.tcl` in the same folder draws everything into an empty block design. Draw it yourself first, and use the script to compare.

## What you should see

1. The display counts: 0001, 0002 ... After 0059 comes **0100**: one minute.
2. **SW0 up** stops the clock. SW0 down lets it go on from the same time.
3. **BTN0** sets it to 0000, also while it is stopped.
4. After 5959 it begins again at 0000.

Compare it with your phone for some minutes. It should not drift.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## How do you test a clock without waiting for an hour?

Make the seconds shorter. In the test, `one_second` counts only to 9, so a "second" has 10 ticks. All other blocks are the same. The simulator then runs through an hour in moments:

```text
after 59 seconds: 0059
after 60 seconds: 0100
after 3599 seconds: 5959
after 3600 seconds: 0000
0 wrong
```

## Now try this

1. **Hours:** show hours and minutes instead of minutes and seconds. How many counters do you need?
2. **Let the dot blink** once a second. Hint: which bit of `one_second` is 0 for the first half and 1 for the second half? None is exact, but the top one is near enough.
3. **Set the time:** a button that moves the minutes on quickly. Use the block from [V5](../verilog/05_button.md).
4. Pack one digit (counter and gate) into a block with **Create Hierarchy**, as in D2.

## If something goes wrong

| What you see | Fix |
|---|---|
| It counts much too slowly, or not at all | The value of `one_second`: it must be `5F5E0FF`, in hex |
| All digits stay at 0 | A **CE** wire is missing, or SW0 is up |
| The tens change with every second | The gate gets only one input, or **THRESH0** has the wrong value |
| It shows 0060 | **Final Count Value** of `sec_10` must be 5 |
| The digits are in the wrong order | The order at **In0** to **In3** |

## Read more (official)

- RealDigital: [IP Integrator](https://www.realdigital.org/doc/5d91d176541c7ce2639afe249e6783ea), about drawings with blocks
- In the settings window of each block, **Documentation** at the top opens the manual from AMD

**Back to:** [D2: Your own block, used four times](02_adder4.md)

**Next:** [D4: A light show from memory](04_show.md)

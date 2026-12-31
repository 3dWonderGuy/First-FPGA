# Part III b: The simulator

The simulator plays your circuit on the laptop. **Why bother, when you have a board?** On the board you see ten lights. Here you see every wire inside, at every moment, and you can stop the time.

The pictures show the blinking light from [V4](../verilog/04_blink.md).

## Five kinds of simulation

![The five kinds](img/t_simmenu.png)

| Kind | Tests | Use |
|---|---|---|
| **Behavioral** | Your code, as you wrote it | **Always this one** |
| **Post-Synthesis Functional** | The chosen parts of the chip | If synthesis may have understood you wrongly |
| **Post-Synthesis Timing** | The same, with estimated delays | Rarely |
| **Post-Implementation Functional** | The placed parts | Rarely |
| **Post-Implementation Timing** | With the real delays of the wires | Very slow. The timing report answers this better |

## The four areas

![The simulator](img/t_sim.png)

| Area | Shows |
|---|---|
| **Scope** | The parts of your circuit, as boxes in boxes. `my_circuit` is inside `blink_test` |
| **Objects** | The wires and registers of the part you clicked in Scope |
| **Untitled 1** | The waves: time goes from left to right |
| **Tcl Console** | The text from `$display`. **Your test result is here** |

!!! warning "Trap 1: it stops too early"
    Vivado runs only **1 µs** by itself. In the picture, `n` is 101, but the test goes to 1000. So the result has not come yet. No error, no "wrong", nothing at all.
    Click **Run All** (F3).

!!! warning "Trap 2: the waves disappear"
    After **Run All**, Vivado jumps to the line with `$finish` in your code. The waves are still there: click the tab **Untitled 1**.

## The play buttons

They are at the top, and only there while a simulation is open.

| Button | Key | Does |
|---|---|---|
| **Restart** | Ctrl+Shift+F5 | Back to time 0 |
| **Run All** | F3 | Runs until `$finish` |
| **Run for 10us** | Shift+F2 | Runs for the time in the box next to it |
| **Step** | F8 | One line of the code |
| **Break** | F5 | Stops a test that never ends |
| **Relaunch Simulation** | | **After every change in the Verilog** |

**Restart or Relaunch?** Restart plays the **old** code again. Relaunch reads your files again. If a correction seems to do nothing, you probably clicked Restart.

## The buttons of the waves

| Button | Does |
|---|---|
| **Zoom Fit** | Shows the whole time. Click this first |
| **Go to Time 0**, **Go to Last Time** | To the start and the end |
| **Go to Cursor** | Finds the yellow line again |
| **Previous / Next Transition** | Click a signal first. Then it jumps to where this signal changes |
| **Add Marker** | A second line, to measure the time between two moments |
| **Swap Cursors** | Changes the main line with the second one |
| **Save Waveform Configuration** | Keeps your list of signals for next time |

**Next Transition** is the most useful one. You look for a pulse of 10 ns in a second of time? Click the signal, then the button.

![The waves from time 0](img/t_wave.png)

Read the picture: `clk` goes up and down every 10 ns. `slow` changes after five ticks, at 45 ns. That is what `HALF(5)` in the test says.

**A green block instead of a wave?** Then the signal changes so often that there is no room to draw it. Zoom in.

## Look inside your circuit

At first you see only the signals of the test. The interesting ones are deeper.

1. In **Scope**, click `my_circuit`.
2. In **Objects**, right-click a signal, such as `count`, and choose **Add to Wave Window**.

    ![The menu of a signal](img/t_objects.png)

3. The new line has no past. Click **Restart**, then **Run All**.

**Why step 3?** Vivado writes down only the signals that you asked for. It cannot know what `count` was before.

## Read the numbers

Numbers are shown in **hex**. `3e8` is 1000. Right-click the signal, **Radix**, and choose **Unsigned Decimal**.

## Colours and letters

| You see | Means | Usual reason |
|---|---|---|
| **X**, red | Unknown | A register never got a first value, or two things drive one wire |
| **Z**, blue | Not connected | A wire is missing in the test |

An X spreads: X plus 1 is X. So look for the **first** X in time. That is where the mistake is.

## Longer than 1 µs by itself

**Settings > Simulation**, tab **Simulation**, line `xsim.simulate.runtime`. Write `all` instead of `1000ns`. Do it only if your test has a `$finish`, or it never stops.

## Read more (official)

- RealDigital: [The simulator](https://www.realdigital.org/doc/8b5ffef81fd0d0a8ab8554ad6cffa863)

Next: [Part III c: The chip and the board](3c-chip-and-board.md)

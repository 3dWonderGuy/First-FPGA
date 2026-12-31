# V5: A button that counts

**You will make:** a counter that goes up by one each time you press BTN0. In fact two counters: one careful, one not.

**You will learn:** why a button is harder than a switch, and how to build a clean button block that you can use in every later project.

!!! note "Test status"
    The simulation pressed a bouncing button 10 times: the careful counter counted 10, the other one 25. Timing is met. On a rev D
    board, the careful counter goes up by one with each press (2026-12-30).

**You need:** only the board and Vivado. Do [V4](04_blink.md) first, for the clock and `always @(posedge clk)`.

## The idea

The first try usually looks like this:

```verilog
always @(posedge clk)
    if (btn) count <= count + 1;     // wrong!
```

You press once, and the lights go mad. A short press lasts a tenth of a second. That is **10 million clock ticks**, so it counts 10 million.

There are three problems, and each has a small solution:

| Problem | Why | Solution |
|---|---|---|
| One press counts millions | The button is down for millions of ticks | Count only the **moment** it goes down |
| One press counts 2 or 3 | The metal inside jumps a little and touches several times. This is called **bounce** | Believe a change only after it has been **steady** for a while |
| Rarely, something strange happens | Your finger does not follow the clock. A change can come exactly at a tick | Send it through **two flip-flops** first |

## Part 1: The button block

Make a project named `my_button`, and create the design source `button`:

```verilog
--8<-- "examples/v5_button/button.v"
```

### 1. Follow the clock

A flip-flop needs its input to be still for a tiny moment around the tick. A finger does not care about that. If the input changes just then, the
flip-flop can hang between 0 and 1 for a short time. This is called **metastability**.

The second flip-flop looks one tick later. By then the first one has almost surely decided. That is why there are two, and why only `second` is
used after that.

`ASYNC_REG` tells Vivado what these two are for, so it places them close together.

### 2. Wait until it is steady

While the button bounces, `second` keeps going back to the old value, and `count` starts again at 0. Only after 1,000,000 ticks (10 ms) without
going back does `level` change.

10 ms is long for the circuit and short for you: you do not feel it.

### 3. Find the moment

`before` is always one tick behind `level`. So there is exactly **one tick** where `level` is already 1 and `before` is still 0. That is the
press:

```text
level     0 0 0 1 1 1 1 1 1
before    0 0 0 0 1 1 1 1 1
pressed   0 0 0 1 0 0 0 0 0
```

You will see this trick everywhere. It is called an **edge detector**.

## Part 2: Two counters

Create `button_counter`:

```verilog
--8<-- "examples/v5_button/button_counter.v"
```

- The same block is used three times. With `STEADY` = 1 it does not wait, so it sees every bounce.
- `.level()` with nothing inside means: this wire is not used here.
- `if (quick_press) quick <= quick + 1;` runs at every tick, but `quick_press` is 1 for only one tick per press. The clock is still the only thing in
  `posedge`. **Never write `always @(posedge button)`:** then every bounce is a clock tick.

Add `pins.xdc` (**constraints**) and `button_test.v` (**simulation source**) from
[examples/v5_button](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v5_button). Check that `button_counter` is the top module.

## Part 3: Simulate a bad button

The test plays a button that jumps back and forth before it is still:

```verilog
--8<-- "examples/v5_button/button_test.v"
```

`task` is a small helper for tests, so you do not write the same thing again and again. `$urandom` gives random numbers: real bounces are never
the same.

After **Run All**:

```text
10 presses: clean counted 10, quick counted 25
0 wrong
```

![Two presses, counted as 2 and as 6](img/v5_waves.png)

Look at `btn`: that is **two** presses with bounces. `clean` says 2, and `quick` says 6. You can also see that `level` comes a little later than
`btn`: that is the waiting time.

This is a good example of why simulation matters. On the board, you would only see "sometimes it is wrong".

## Part 4: See it, build it, load it

**Open Elaborated Design:**

![Three button blocks and two counters](img/v5_drawing.png)

Three times the same block, and two counters as in V4. New is **CE** at the flip-flops: *clock enable*. It means "take the new value at this tick only
if CE is 1". This is your `if (quick_press)`.

Then **Generate Bitstream**. Look at **WNS** (here 5.0 ns, so it is fine), and load it as in
[V1](01_switches.md#part-5-build-it-and-load-it).

## What you should see

| Lights | Shows |
|---|---|
| LD0 to LD4 | The counter that does not wait, in binary |
| LD5 to LD9 | The careful counter, in binary |

1. Press **BTN1**: all ten lights go off.
2. Press **BTN0** a few times. The careful counter goes up by exactly one each time.

    | Presses | LD5 | LD6 | LD7 | LD8 | LD9 |
    |---|---|---|---|---|---|
    | 1 | on | | | | |
    | 2 | | on | | | |
    | 3 | on | on | | | |
    | 4 | | | on | | |
    | 5 | on | | on | | |

3. Compare it with LD0 to LD4. If the button bounced, the two numbers are different.

**Do they always stay the same?** Then your button is a good one. RealDigital writes that the buttons on this board typically bounce one to several
times, but only for some millionths of a second. Press slowly, press at the edge, and let go slowly: more bounces come then. After 31, both start
again at 0.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. Count **down** with BTN2. You need one more button block and one more pin from the [pins page](../reference/pins.md).
2. Set the 10 ms to half a second: `50_000_000`. The counter in `button.v` is too small for that. How many bits do you need? How does the button feel
   now?
3. Make LD0 change between on and off with each press, like a lamp with one button.
4. Measure the bounce: count how many ticks pass between the first and the last change of `second`.

## If something goes wrong

| What you see | Fix |
|---|---|
| One press fills all lights | You used `level` instead of `pressed` |
| Nothing happens | Did you hold it for at least 10 ms? Is `STEADY` larger than `count` can reach? |
| The build says that `pin` has no place | `button` is the top module. Right-click `button_counter`, **Set as Top** |
| Both counters are always 0 | BTN1 clears them. Do the pins of BTN0 and BTN1 match? |

## Read more (official)

- RealDigital: [Switch bounce](https://www.realdigital.org/doc/49c53dbf5b54b73f393d18a87f7c3fe0), with pictures of real bounces
- RealDigital: [Project 5: Using interrupts](https://www.realdigital.org/doc/f37660e196405e98d115d8bf56806ea4), about the bounce of this board's
  buttons, and how a processor handles them
- RealDigital: [Flip-flops](https://www.realdigital.org/doc/c5426c7a20a5a495dc251e9050a3b3b4)

**Next:** [V6: Numbers on the display](06_display.md)

# V4: A blinking light

**You will make:** a light that blinks once a second, and four more that blink faster and faster.

**You will learn:** what a clock and a flip-flop are, how a circuit measures time, and what Vivado's timing numbers mean.

!!! note "Test status"
    The simulation checked 1000 clock ticks, with 0 wrong. Timing is met. On a rev D board, LD0 blinks
    once a second and the others faster (2026-12-30).

**You need:** only the board and Vivado. Do [V1](01_switches.md) for the clicks first.

## The idea

The circuits in V1 to V3 have **no memory**. The lights depend only on the switches at this moment. Such a circuit cannot blink, because
nothing changes.

To blink, it must remember something and change it later. That takes two new things:

| New thing | What it does |
|---|---|
| **Clock** | A wire that goes up and down for ever, here 100 million times a second. It says *when* |
| **Flip-flop** | Remembers one bit. It takes a new value only at the moment the clock goes up. It says *what was* |

So the plan is: count the ticks. After 50 million, half a second is over. Flip the light and start again.

**Why not "wait half a second", as in C?** Waiting is something a processor does between two steps. A circuit has no steps. It is always
there, and can only count.

## Part 1: The circuit

Make a project named `my_blink`, and create the design source `blink`:

```verilog
--8<-- "examples/v4_blink/blink.v"
```

| Piece | Meaning |
|---|---|
| `reg [25:0] count = 0;` | 26 flip-flops that hold a number. They start at 0 |
| `always @(posedge clk)` | "At every rising edge of the clock." You will find this line in almost every real project |
| `count <= count + 1;` | After this tick, `count` holds one more than before |
| `slow <= ~slow;` | After this tick, the light is the opposite of what it was |
| `parameter HALF` | A number you can change from outside. The simulation uses this |

### Why `<=` and not `=`

`<=` means: look at all values **now**, and change them all together at the tick. That is what real flip-flops do. All of them hear the same clock and
change at the same moment.

A simple rule that keeps you out of trouble: inside `always @(posedge clk)`, always write `<=`.

### How big must the counter be?

Each extra bit doubles how far you can count. 25 bits reach 33 million: not enough for 50 million. 26 bits reach 67 million. So `[25:0]`.

### Blinking without a comparison

`ticks` just counts for ever. Its lowest bit changes at every tick, the next bit half as often, and so on. So every bit is already a blinking
light, each one half as fast as the one before it:

| Light | Bit | Blinks per second |
|---|---|---|
| LD1 | 24 | about 3 |
| LD2 | 23 | about 6 |
| LD3 | 22 | about 12 |
| LD4 | 16 | about 763 |

This is easy, but you only get the speeds that happen to come out. For exactly one second, you need the comparison.

Now add `pins.xdc` (**constraints**) and `blink_test.v` (**simulation source**) from
[examples/v4_blink](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v4_blink). The pin file has a new line:

```text
create_clock -period 10.000 -name clk [get_ports clk]
```

It tells Vivado how fast the clock is: one tick every 10 nanoseconds. Without it, the circuit is still built, but nobody checks if it is
fast enough.

## Part 2: Simulate something slow

Simulating one real second means 100 million ticks. That takes far too long. So the test makes the wait short: 5 ticks instead of
50 million.

```verilog
--8<-- "examples/v4_blink/blink_test.v"
```

`#(.HALF(5))` changes the number for this test only. The circuit itself stays the same.

Run it as in V1. The Tcl Console shows:

```text
Checked 1000 ticks, 0 wrong
```

The waves show how it works. To see `count`, click **my_circuit** in the **Scope** panel, drag `count` from **Objects** into the
waves, then click **Restart** and **Run All** at the top.

![The counter goes from 0 to 4, then the light flips](img/v4_waves.png)

`count` goes 0, 1, 2, 3, 4 and back to 0. Each time it goes back, `slow` flips. Everything changes only where `clk` goes up.

**Why `HALF - 1`?** From 0 to 4 are *five* ticks. With `HALF`, it would be six. Try it: the test finds 504 mistakes. On the
board you would never notice, but in a clock that runs for days you would.

## Part 3: See it

**Open Elaborated Design** shows:

![Adder, counter and flip-flops](img/v4_drawing.png)

- The circle with a plus is the adder from [V3](03_adder.md).
- `RTL_REG` are the flip-flops. The stacks are many side by side. `clk` goes to all of them.
- The wire from the output of `count` goes back to the adder. **This loop is the counter**: the old value plus one
  becomes the new value.
- `RTL_MUX` is your `if`: it chooses between "plus one" and "zero".

## Part 4: Build, and read the timing

Click **Generate Bitstream** as before. When it is done, choose **Open Implemented Design**. Then click the **Timing** tab at the bottom.

![Worst negative slack is 5.672 ns](img/v4_timing.png)

**What does this mean?** At a tick, `count` changes. The new number runs through the adder, and its answer must arrive at the flip-flops **before the
next tick**, 10 ns later. If it is late, they store nonsense.

| Name | Meaning | Good is |
|---|---|---|
| **WNS** | Time left over on the slowest path | Not below 0 |
| **WHS** | The new value does not arrive too *early* either | Not below 0 |
| **Failing Endpoints** | Flip-flops that would store nonsense | 0 |

Here 5.7 of the 10 ns are left over. So this circuit is about twice as fast as it needs to be. **Look at WNS in every project with a clock.** A circuit with
negative WNS may work today and fail when the chip gets warm.

The **Device** tab shows where your circuit sits in the chip:

![The whole chip, with a few light blue dots](img/v4_chip.png)

The few light blue dots on the right are all of it: 52 flip-flops and 8 LUTs. The counters use the special carry wires (`CARRY4`) that V3 did not
need yet.

## Part 5: Load it

**Open Hardware Manager**, **Auto Connect**, **Program device**, as in [V1](01_switches.md#part-5-build-it-and-load-it).

## What you should see

- **LD0** blinks once a second: half a second on, half a second off. Count 10 blinks and look at a watch: it should take 10 seconds.
- **LD1, LD2, LD3** blink faster and faster.
- **LD4** seems to be always on, but a little darker. It blinks 763 times a second, and your eye sees only the average.

LD4 is a useful trick: a light that is on half of the time looks dimmer. The colour lights in [C10](../c/10_colour.md) make their colours
this way.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. Make LD0 blink twice a second. Which number do you change?
2. Set `HALF` to `250_000_000`, for 2.5 seconds. **The light never changes.** Why? Hint: how far can `count` count?
   Then repair it.
3. Make LD0 flash: on for a tenth of a second, off for the rest. Hint: count a whole second, and use
   `assign flash = (count < 10_000_000);`.
4. Look for the slowest bit of `ticks` that still looks steady to you. Try bits 17 to 21.

## If something goes wrong

| What you see | Fix |
|---|---|
| LD0 is always off or always on | Is `clk` in `pins.xdc` at H16? Is `count` big enough? |
| The timing table shows **NA** or no clock | The `create_clock` line is missing |
| In the waves, everything is `X` | The `= 0` after `reg` is missing, so nobody knows the first value |
| The simulation never ends | `$finish` is missing, or the test uses the long wait |

## Read more (official)

- RealDigital: [Flip-flops](https://www.realdigital.org/doc/c5426c7a20a5a495dc251e9050a3b3b4)
- RealDigital: [Counters](https://www.realdigital.org/doc/9a83f05edc538735b297f8df1c12bd2c)
- RealDigital: [Clock dividers](https://www.realdigital.org/doc/9c21eab4a0f85c50486858a87380d1f6)
- RealDigital: [Verilog for flip-flops and registers](https://www.realdigital.org/doc/81ff0dfedf071addc5ca854c4c15c2a9)

**Next:** [V5: A button that counts](05_button.md)

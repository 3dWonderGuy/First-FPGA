# V9: Fading lights

**You will make:** a light you can dim with the switches, two lights that breathe, and a colour light that goes through the whole rainbow.

**You will learn:** how a wire that knows only 0 and 1 can make "a little bit of light", why your eye needs a correction, and how to repair a circuit that is
nearly too slow.

!!! note "Test status"
    The simulation measured all 256 brightness levels and followed the colours for 1600 steps, with 0 wrong. Timing is met. On a rev D board, the
    lights fade and LD0 follows the switches (2026-12-30).

**You need:** only the board and Vivado. Do [V4](04_blink.md) first.

## The idea

A pin is on or off. There is no "half on". But in V4 you saw that LD4 looked darker, because it was off half of the time and blinked too fast to see.

So: switch the light on and off very fast, and choose **how long** it is on.

```text
off       ________________________
a little  #_______#_______#_______
half      ####____####____####____
nearly    #######_#######_#######_
```

This is called **PWM** (pulse width modulation). It is not only for lights: motors, power supplies and the sound in [C16](../c/16_music.md) use it too.

## Part 1: The dimmer

Make a project named `my_fade`, and create `dimmer`:

```verilog
--8<-- "examples/v9_fade/dimmer.v"
```

The whole trick is one line: `out <= (count < level);`. The counter goes round and round, and the light is on while the counter is below the level.

- **Why does it count to 254 and not 255?** With 255 steps in a round, level 0 is never on, and level 255 is always on. With 256 steps, "full" would
  still have a tiny gap.
- **Why does each step take 1 microsecond?** A round is then 255 microseconds, so the light blinks about 3900 times a second. That is far too fast to see, and
  slow enough for the light to follow well.

This is your third block for later projects, after the button and the display.

## Part 2: Something that moves

`breathe` goes from 0 to 255 and back:

```verilog
--8<-- "examples/v9_fade/breathe.v"
```

`rainbow` makes three numbers, for red, green and blue:

```verilog
--8<-- "examples/v9_fade/rainbow.v"
```

A colour light mixes three colours. The way round the colour circle has six parts. In each part one colour is full, one is off, and one moves. `{red, green, blue} = {...}` sets
three values in one line.

## Part 3: Put it together

```verilog
--8<-- "examples/v9_fade/fade_top.v"
```

### Why the square?

Your eye does not measure light like a machine. In the dark, a small change looks big. In bright light, you do not notice it. So a light at level 128 of 255 looks much
brighter than "half".

If you want the breathing to **look** even, the small levels must be made even smaller. The simple way is to multiply the number by itself and keep the
upper half:

| Level | Square, upper 8 bits |
|---|---|
| 0 | 0 |
| 64 | 16 |
| 128 | 64 |
| 192 | 144 |
| 255 | 254 |

LD4 shows the plain way, and LD5 the corrected one. Look at them side by side. Screens and photos do the same. There it is called **gamma**.

Add `pins.xdc` (**constraints**) and `fade_test.v` (**simulation source**) from
[examples/v9_fade](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v9_fade).

## Part 4: See curves in the simulation

```text
Measured 256 levels, 0 wrong
Followed 1600 steps: breathing from 0 to 255, 0 wrong
```

The first test counts how long the light is really on, for every level. The second one checks that the colours never jump.

Numbers that change slowly are hard to read. But Vivado can draw them as curves: right-click a wave, then **Waveform Style**, **Analog**.

![The Waveform Style menu](img/v9_analog.png)

![Red, green and blue rise and fall one after another](img/v9_waves.png)

Now you can see the six parts of the rainbow. `by_hand` at the bottom gets wider as `sw` goes up: that is the PWM.

## Part 5: Nearly too slow

The first version of this circuit had no flip-flops after the multiplications:

```verilog
wire [15:0] r2 = r * r;          // first version
```

It worked, but look at the timing:

| | WNS (time left over) |
|---|---|
| First version | **0.329 ns** of 10 |
| This version | **2.508 ns** of 10 |

What happened? Within one tick, the signal had to go through the choice of colours, **then** the multiplication, **then** the comparison in the dimmer. Multiplying is many
adders in a row, so it takes long.

The repair is to put flip-flops in between:

```verilog
always @(posedge clk) r2 <= r * r;
```

Now there is one tick for multiplying and the next tick for comparing. The colour comes one hundred-millionth of a second later, and nobody will ever notice. This is called a
**pipeline**, like a production line: each step is shorter, so the line can run faster. It is the most important way to make circuits fast.

**How do you find the slow place?** Open **Timing** as in [V4](04_blink.md#part-4-build-and-read-the-timing) and click the blue number at WNS. Vivado shows the path: from which
flip-flop, through what, to which one. Here it said from `my_rainbow/part` to `d_red/out`.

Now **Generate Bitstream** and load it as in [V1](01_switches.md#part-5-build-it-and-load-it).

## What you should see

| Light | What it does |
|---|---|
| **LD0** | As bright as SW0 to SW7 say. SW7 alone is half of the light, SW0 alone almost nothing |
| **LD1** | Always full, to compare |
| **LD4** | Breathes, about 5 seconds for one breath. It seems to be bright for most of the time |
| **LD5** | Breathes at the same time, but looks more even |
| **LD10** | Red, yellow, green, cyan, blue, magenta, and round again in about 8 seconds |

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. Put up only SW7, and compare LD0 with LD1. Is it half as bright? That is why the square is needed.
2. Set `STEP` to `100_000` in the build. Then the counter in `dimmer.v` needs more bits. Now you see the light flicker at low levels, and the trick is revealed.
3. Let the brightness of LD0 follow the number of presses, with `button.v` from V5.
4. Use `rainbow` on LD10 and on LD11, but let LD11 be half a circle behind.

## If something goes wrong

| What you see | Fix |
|---|---|
| The light is only on or off | `level` is one wire and not eight: `[7:0]` is missing |
| It jumps from bright to dark | A number went over 255 and started at 0 again |
| The colours are wrong | Red, green and blue are mixed up in `pins.xdc` |
| WNS is below 0 | Put flip-flops into the slowest path |

## Read more (official)

- RealDigital: [Pulse width modulation](https://www.realdigital.org/doc/822e17a669a05f748c80af2274478bb5), for lights and for sound
- RealDigital: [Project 4: A PWM block](https://www.realdigital.org/doc/6136c69c3acc4bf52bc2653a067e36cc), the same idea, controlled by a program

**Next:** [V10: The recorder](10_recorder.md)

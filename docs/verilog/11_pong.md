# V11: Pong on a monitor

**You will make:** a video game. A ball flies over your monitor, you move a paddle with two buttons, and the number display counts your points. There is no
processor and no program in it.

**You will learn:** how a circuit draws a picture without storing it, how to ask "is this dot inside a circle?", and how to use a second clock.

!!! note "Test status"
    In the simulation, a robot played 5000 pictures without a miss, and the ball and the paddle always stayed inside the walls. The `screen` block sends exactly
    the same signals as the circuit of [C14](../c/14_hdmi.md), which works on a real monitor (60,000 dots compared, 0 different). Timing is met. On a rev D board,
    the game works on a real monitor (2026-12-30).

**You need:** the board, Vivado, and an HDMI monitor with a cable. Do [V8](08_reaction.md) first.

## The idea

A picture has 640 x 480 dots. That is 307,200 dots, and each needs 24 bits for its colour: more than 7 million bits. This chip has memory for only 1.8 million.

The trick: **do not store the picture at all.** The cable sends the dots one after another, from left to right and from top to bottom. So the circuit needs to know only one
thing at a time: *which colour has the dot that is being sent now?*

```mermaid
flowchart LR
    screen -- "x, y: which dot?" --> paint
    paint -- "its colour" --> screen
    screen -- "picture finished" --> rules
    rules -- "where are ball and paddle?" --> paint
    buttons --> rules
    rules -- "point" --> score
```

| Block | Its job |
|---|---|
| `screen` | Goes through all dots and sends them. Knows nothing about the game |
| `paint` | Answers the question: which colour? Knows nothing about cables or rules |
| `rules` | Moves the ball and the paddle, 60 times a second. Knows nothing about colours |

Each block is easy, because it does not care about the others. You can change the colours without breaking the rules.

## Part 1: The screen block

Make a project named `my_pong`, and create `screen`:

```verilog
--8<-- "examples/v11_pong/screen.v"
```

You do not need to understand every line. Use it like a bought part: it gives you `x` and `y`, and you give it a colour. It is your fifth block for later projects.
It needs two helpers, `tmds_encode.v` and `tmds_send.v`, which are explained in [C14](../c/14_hdmi.md#why-it-works).

### A second clock

A monitor wants 25 million dots a second, but our clock makes 100 million ticks. The chip has a special part for making other clocks, the **MMCM**. Here it makes
`dot` (25 MHz) and `fast` (125 MHz, for the bits in the cable).

The most important rule is: **everything in the game uses `dot`**, not `clk`. If one half of a circuit uses one clock and the other half another one, signals between them
arrive at bad moments, just like the button in V5. With one clock for everything, there is no such problem.

That is why the numbers in `pong.v` are smaller: at 25 MHz, 10 ms are only 250,000 ticks.

## Part 2: The painter

```verilog
--8<-- "examples/v11_pong/paint.v"
```

There is no "draw a circle" in a circuit. You turn it round: for every dot, you ask if it is inside.

- **Rectangle:** is `x` between left and right, and `y` between top and bottom?
- **Circle:** how far is the dot from the middle? You know `a² + b² = c²` from school. The dot is inside if `a*a + b*b` is at most the radius times
  itself. So you never need a square root, which would be a large circuit.
- **Chess board:** `x[5]` changes every 32 dots, because bit 5 is worth 32. XOR makes the pattern.

**Why `signed`?** Left of the ball, `x - ball_x` is below zero. A normal number cannot do that: it would jump to a very large one.

**Who is in front?** The first true `if` wins. So the order of the lines is the order of the layers.

## Part 3: The rules

```verilog
--8<-- "examples/v11_pong/rules.v"
```

Everything happens at `move`, once per picture. `new_picture` comes just after the last visible dot. So the ball moves in the pause between two pictures, and
you never see it cut in half.

The ball does not remember an angle. It remembers only **left or right** and **up or down**. Bouncing means turning one of the two round.

## Part 4: Put it together

```verilog
--8<-- "examples/v11_pong/pong.v"
```

Add `button.v` from V5, the display files from V6, and `pins.xdc` (**constraints**) and `pong_test.v` (**simulation source**) from
[examples/v11_pong](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v11_pong). The HDMI pins have another voltage standard, `TMDS_33`, because each signal uses a pair of
wires.

## Part 5: Let a robot play

You cannot play in a simulation, but the test can:

```verilog
right = (ball_x > paddle + 60);          // the robot follows the ball
left  = (ball_x < paddle + 40);
```

```text
The robot played 5000 pictures: 24 points, 0 misses
Without looking at the ball: 10 misses
0 wrong
```

The second line is important too: a game that you cannot lose would also be wrong.

The test also asks `paint` for all 307,200 dots and writes them into a file. So you see your picture **before** you build anything:

| The game | A miss |
|---|---|
| ![Ball, paddle and walls](img/v11_game.png) | ![The background is red](img/v11_missed.png) |

The files are `game.ppm` and `missed.ppm`, in the folder `my_pong.sim/sim_1/behav/xsim` of your project. Most picture programs on Linux can open them.

!!! tip "A mistake that the robot found"
    In my first version, the ball went two dots into the side walls before it turned. On a monitor you would hardly see that. The test checked the position in every
    picture and found it at once. The reason: the ball learns about the wall only **one picture later**, and by then it has moved on. So it must turn a bit earlier.

## Part 6: Build and load it

**Generate Bitstream**, and load it as in [V1](01_switches.md#part-5-build-it-and-load-it).

**WNS** is 26 ns here. That is a lot, because one tick of the `dot` clock takes 40 ns and not 10. A slower clock leaves more time to work, so `paint` can multiply without the extra
flip-flops of [V9](09_fade.md#part-5-nearly-too-slow).

Vivado shows about ten warnings that `MMCME2_BASE` has unconnected ports. We simply do not use these outputs.

## What you should see

1. Connect the monitor to the **HDMI** port and choose this input on the monitor.
2. You see grey walls, a dark blue chess board, a yellow ball and a green paddle.
3. **BTN0** moves the paddle to the right, **BTN1** to the left. Hold the button down.
4. Each hit gives one point on the number display.
5. If you miss, the background turns red for one second. Then a new game begins with 0 points.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. Change the colours in `paint.v`. A colour is `24'hRRGGBB`, as on web pages.
2. Make the paddle smaller. You must change it in `paint.v` **and** in `rules.v`. How could one number be enough? (Hint: a `parameter`, as in V5.)
3. **Make it harder:** the ball gets faster after every 5 points.
4. **For two players:** a second paddle at the top, with BTN2 and BTN3.
5. Let the ball change its colour with `rainbow.v` from V9.

## If something goes wrong

| What you see | Fix |
|---|---|
| "No signal" | Choose the right input on the monitor. Some monitors look for a signal only after you plug the cable in again |
| The picture is there, but nothing moves | `move` must be connected to `new_picture` |
| The ball is a strange shape, or everywhere | `signed` is missing in `paint.v` |
| The ball flies through the paddle | It moves 4 dots per picture. The zone where it can hit must be larger than that |
| The buttons react slowly | `STEADY` is still 1,000,000. With the `dot` clock that is 40 ms |

## Read more (official)

- RealDigital: [HDMI on the Blackboard](https://www.realdigital.org/doc/189f72e0ee822643d7946fb639754841)
- RealDigital: [Analog and digital displays](https://www.realdigital.org/doc/594213b2335f9442054709263d61afe5), about lines, pictures and the pauses between them
- RealDigital: [The Clocking Wizard](https://www.realdigital.org/doc/ae6ce4fbf81065307776fd9d0911ec7d), a window for making other clocks

**Next:** [V12: Your own photo](12_photo.md)

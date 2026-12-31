# Build Flappy Bird yourself, 1: the picture

**You will make:** the picture of the game, in five small steps. After each step you load it and see something new on your monitor.

**You will learn:** how a circuit "draws" without any memory for the picture, and how to think in questions about one dot.

This is the slow version of [VC2](02_flappy.md). It has three parts:

1. **The picture** (this page): only Verilog, no processor.
2. [**The wiring**](02b_wiring.md): connect the picture to the processor.
3. [**The game**](02c_game.md): the rules in C, in five small programs.

!!! note "Test status"
    All five steps were built for the board without errors, and the pictures here come from the simulator (2026-12-30).
    The finished painter from step 5 was seen on a real monitor, as part of the whole game. All five steps load on a rev D board, but the small ones were not yet seen on a monitor.

**You need:** the board on USB with **JP2 on JTAG**, and an HDMI monitor. It helps to know [V1](../verilog/01_switches.md) (making a project) and [V11](../verilog/11_pong.md) (the first picture).

## How do you even start with something this big?

You don't build a game. You build **the smallest thing that shows something**, and then you change one thing at a time. If it breaks, you know what broke it: the last thing you changed.

So first, take the game apart. What do you see?

```mermaid
flowchart TD
    G[Flappy Bird] --> P[A picture]
    G --> R[Rules]
    P --> S[A signal the monitor understands]
    P --> D["Things: sky, ground, pipe, bird, text"]
    R --> M["Moving: gravity, pipes"]
    R --> C[Crashes and points]
    R --> T["States: ready, playing, over"]
```

Everything on the left is for the FPGA, everything on the right for C. We start with the picture, because then you can **see** if the rest works.

## The one idea behind the picture

A program would draw like a person: take a yellow pen, draw the bird, take a green pen, draw a pipe. For that it needs paper: a memory with all 640 x 480 dots. Our FPGA does not have enough memory for that.

The circuit does it the other way round. The monitor gets the dots one after another, from left to right and from top to bottom, 25 million in a second. For each dot, the circuit gets **one question**:

> "I am at x = 160, y = 210. Which colour?"

It has 40 nanoseconds to answer. Then comes the next dot. So nothing is ever "drawn". There are only answers.

The block `screen` asks the questions. You already have it from V11, and you never need to change it:

| Signal | Direction | Meaning |
|---|---|---|
| `clk` | in | The 100 MHz clock of the board |
| `dot` | out | A new, slower clock: one tick for each dot. Your own flip-flops use this one |
| `x`, `y` | out | The question: which dot is it? `y` = 0 is at the **top** |
| `red`, `green`, `blue` | in | Your answer, 0 to 255 each |
| `new_picture` | out | 1 for one tick after each picture, about 60 times a second |
| `hdmi_...` | out | Straight to the pins |

Inside, it makes the clocks, counts x and y, and sends the colours through the cable. [V11](../verilog/11_pong.md) explains it. This is an important habit: **once a block works, stop thinking about its inside.**

## Make the project

One project is enough for all five steps.

1. In Vivado, click **Create Project**. Name `my_flappy_steps`, folder `~/fpga`, kind **RTL Project**, chip `xc7z007sclg400-1`.
2. **Add Sources > Add or create design sources > Add Files**. Choose all the `.v` files in `~/fpga/vc2_steps/circuit`.
3. **Add Sources > Add or create constraints > Add Files**. Choose `pins.xdc` from the same folder.

    !!! tip "Type it yourself"
        You learn more if you type the step files (`step1_...` to `step5_...`) instead of adding them. Use **Create File** for those, and add only `screen.v`, `tmds_encode.v`, `tmds_send.v`, `bird.v`, `flappy_paint.v` and `pins.xdc`.

4. In **Sources**, right-click `step1_colours` and choose **Set as Top**. The top is the one module that Vivado builds. The others wait.
5. **Generate Bitstream**, then **Open Hardware Manager > Open target > Auto Connect > Program device**.

For the next step you only repeat 4 and 5 with the next file.

!!! warning "Is the right file loaded?"
    Each step makes its own `.bit` file with its own name. Look at the name in the **Program Device** window before you click **Program**. The old one may still be there.

## Step 1: Answer with a colour

```verilog
--8<-- "examples/vc2_steps/circuit/step1_colours.v"
```

![Colours that change with x and y](img/vc2_step1_colours.png)

Most of this file only plugs `screen` in. The answer is just the last three lines:

- **`assign red = x[7:0];`** At the left edge, x is 0, so there is no red. At x = 255 there is full red. `[7:0]` takes the lowest 8 bits, so at x = 256 it starts again at 0. That is why you see the pattern repeat.
- **`assign green = y[7:0];`** The same from top to bottom.
- **`assign blue = sw[7:0];`** Nothing about x or y: the whole screen gets the same blue. Move SW0 to SW7 and watch.

**Why start with this and not with a bird?** Because it can hardly be wrong. If the screen is black now, the problem is the cable, the pins or the clock, and not your drawing. Later you would search in the wrong place.

**Try:** `assign red = x[7:0] ^ y[7:0];`. The sign `^` is XOR. One gate for each bit, and you get a surprising pattern.

## Step 2: A box that you can move

```verilog
--8<-- "examples/vc2_steps/circuit/step2_box.v"
```

![Sky, ground and a yellow box](img/vc2_step2_box.png)

**A thing is a question with yes or no.** "Is this dot on the bird?" It is, if it is not too far left **and** not too far right **and** not too high **and** not too low:

```verilog
wire on_bird = (x >= 150) && (x < 184) && (y >= bird_y) && (y < bird_y + 24);
```

Four comparisons and an AND. The numbers: the bird is 34 dots wide (184 - 150) and 24 high.

**Why `>=` on one side and `<` on the other?** Then the width is simply 184 - 150 = 34. With `<=`, it would be 35. This mistake is so common that it has a name: *off by one*.

**The layers.** Look at the `always @(*)` block. It looks like a program that paints the sky, then the ground over it, then the bird. In hardware, there is no "then". Vivado builds a chain of switches (multiplexers):

```mermaid
flowchart LR
    S[Sky colour] --> M1{on_ground?}
    G[Ground colour] --> M1
    M1 --> M2{on_bird?}
    B[Bird colour] --> M2
    M2 --> O[red, green, blue]
```

The last switch in the chain decides. That gives the rule for the whole game: **the last line that fits wins, so write from the back to the front.**

**The switches choose the height.** SW0 is worth 1, SW1 2, and so on up to SW8 with 256. All down is 0, the top of the screen. In the picture it is 200: 128 + 64 + 8, so SW7, SW6 and SW3 are up.

You are now doing the job of the processor: you tell the picture where the bird is. Remember this. In part 2 we only replace your fingers by a program.

**Try:** Put the line with `on_bird` before the line with `on_ground` and move the bird down. What is different?

## Step 3: Something that moves by itself

```verilog
--8<-- "examples/vc2_steps/circuit/step3_pipe.v"
```

![A pipe with a gap](img/vc2_step3_pipe.png)

**Movement is a number that changes between two pictures.** Until now, everything was a question without memory. A position must be **remembered**, so we need flip-flops, and that means `reg` and `always @(posedge dot)`:

```verilog
if (new_picture) pipe_x <= (pipe_x < 3) ? 712 : pipe_x - 3;
```

`new_picture` is 1 only once per picture. So 60 times a second, the pipe goes 3 dots to the left: 180 dots a second, and about four seconds for the whole way.

**Without `if (new_picture)`** it would move 3 dots for each *dot* that is drawn, 25 million times a second. You would see only noise.

**Why + 72?** Here is a problem you only notice when you try it. A pipe should slide out of the screen on the left, so its left side has to go to -10, -20 and so on. But our wires know no negative numbers: 0 - 3 becomes a huge number, and the pipe jumps to the right. The trick is to count from a point 72 dots outside:

| Left side on the screen | `pipe_x` |
|---|---|
| 640 (just outside on the right) | 712 |
| 300 | 372 |
| 0 | 72 |
| -68 (just gone on the left) | 4 |

Now the number is never negative. 72 is a little more than the width of a pipe, 68.

**`across`** says how far the dot is from the left side of the pipe. On the pipe it is 0 to 67. Left of the pipe the subtraction goes below 0 and gives a huge number, so one single comparison, `across < 68`, is enough for both sides.

**The gap** is where the pipe is not: `(across < 68) && !in_gap`. One pipe, drawn as "not in the gap", is easier than two.

**Try:** Let `sw[11:9]` choose the speed instead of the 3.

## Step 4: A real bird

```verilog
--8<-- "examples/vc2_steps/circuit/step4_bird.v"
```

![The bird from the table](img/vc2_step4_bird.png)

A bird cannot be described with a few comparisons. So we ask a **table**. Look into `bird.v`. This is one of its three pictures:

```text
00000011111100000      0  nothing (you see what is behind)
00001122213310000      1  black
00012222213331000      2  yellow
00122222213313100      3  white
01222222213313100      4  orange
01111122221333100      5  red
13333312222111110
13333122221555551
01111222215111110
00114444115555100
00001144441111100
00000011111000000
```

Look at it from a distance: the eye with its black dot is on the right, the red beak below it, the white wing on the left. Each digit is one dot. Programmers call such a thing a **sprite**.

Three things happen between "the dot at x, y" and "digit 2, yellow":

1. **Where am I inside the bird?** `bx = x - 150` and `by = y - bird_y`.
2. **Which digit of the table?** The table has 17 x 12 dots, which is tiny on the screen. So we leave out the lowest bit: `bx[5:1]` is bx divided by 2. For bx = 6 and bx = 7 you get the same digit, 3. So each digit is drawn twice in each direction.
3. **Is there anything?** Digit 0 means "nothing here". Then `on_bird` is 0, and you see what is behind. Without `bird_dot != 0`, the bird would fly around in a box.

**Dividing by leaving out a wire** costs nothing: no gates at all. That is why sizes in graphics are so often 2, 4, 8 or 16.

**The wing** has three pictures in the table. `waited` counts 8 screen pictures, then `wing` goes 0, 1, 2, 0 ... This is a counter that switches on another counter, like in [V4](../verilog/04_blink.md).

**Try:** Give the bird a hat. Change some digits in the first line of all three pictures in `bird.v`.

## Step 5: The finished painter

`flappy_paint.v` is the painter of the real game. Now you know everything that it does. It has only **more** of it:

```verilog
--8<-- "examples/vc2_flappy/flappy_paint.v"
```

![The finished painter](img/vc2_step5_painter.png)

Go through it slowly, with this table next to it:

| Lines about | You know it from | What is new |
|---|---|---|
| The bird | Step 4 | Nothing |
| `pipe p0`, `p1`, `p2` | Step 3 | The pipe is a module of its own, used three times. Three pipes are three circuits working at the same moment |
| `cloud`, `bush` | | Circles, see below |
| `star` | | Compares some bits of x with some bits of y. There is no plan behind it: it is just a pattern that looks random |
| `sky` colours | Step 1 | `8'd70 + y[8:2]`: brighter towards the bottom, like in step 1 |
| `u >= 10 && u < 16` | Step 3 | `u` is `across`. A bright stripe and a dark side make a flat pipe look round |
| `(x[4:0] + scroll + y[4:0]) & 16` | | Slanted stripes on the ground. `scroll` moves them |

**Circles.** A dot is inside a circle if its distance from the middle is less than the radius. Pythagoras: `dx*dx + dy*dy < r*r`. No square root is needed. For the clouds, `r*r` is 1500, so the radius is nearly 39.

**Why are there many clouds, but only one calculation?** `cx` uses only `x[5:0]`, the lowest six bits. They start again at 0 after 64 dots, so the same circle comes again and again. It is the same trick as the repeating pattern in step 1.

**The module `pipe`** gets one bundle, `place`, with three numbers in it:

| Bits of `place` | Meaning |
|---|---|
| 9 to 0 | Left side + 72 |
| 18 to 10 | Where the gap begins |
| 26 to 19 | How high the gap is |

It answers three things: `on` (is the dot on the pipe?), `line` (is it on the dark line around it?), and `across`. `cap` is the wide end: 24 dots above and below the gap. There the pipe is 68 wide, everywhere else 60.

To try the painter without a processor, this file plays the processor with your switches:

```verilog
--8<-- "examples/vc2_steps/circuit/step5_painter.v"
```

**SW11** makes it night.

## Look back

You have a complete picture, and you never "drew" anything. All of it is made of:

- comparisons (where?),
- a table (which shape?),
- a chain of switches (what is in front?),
- and a few flip-flops (what moves?).

The bird still needs somebody who tells it where to fly. That is the job of the processor.

This is temporary. To keep a step on the board, see [Keep a program after power-off](../store/index.md).

## If something goes wrong

| What you see | Fix |
|---|---|
| "No signal" | Choose the right input on the monitor. Some monitors look again only after you plug the cable in again |
| The picture of the step before | You loaded the old `.bit`, or forgot **Set as Top** |
| No bird | Its height is set by the switches. With all switches up it is at 511, below the screen |
| `Module <screen> not found` | `screen.v`, `tmds_encode.v` or `tmds_send.v` is not in the project |

## Read more (official)

- RealDigital: [HDMI on the Blackboard](https://www.realdigital.org/doc/189f72e0ee822643d7946fb639754841)
- RealDigital: [Analog and digital displays](https://www.realdigital.org/doc/594213b2335f9442054709263d61afe5), about lines, pictures and the pauses between them

**Next:** [Part 2: The wiring](02b_wiring.md)

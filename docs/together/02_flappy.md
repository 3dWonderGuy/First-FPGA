# VC2: Flappy Bird

**You will make:** Flappy Bird on your monitor, with a day, a night, a robot player, and a best score that is still there after power-off.

**You will learn:** how to divide a job between the FPGA and the processor, how to send many values through few wires, and how to test a game with thousands of games.

![Day](img/vc2_day.png)

!!! note "Test status"
    On a rev D board, a robot played 2,496 games in a row, about 59.4 pictures a second were counted, and the best score was saved on the SD card and read back
    (2026-12-30). The pictures on this page come from the simulator. Played by hand on a real monitor on 2026-12-30.

!!! tip "Too much at once?"
    This page shows the finished game. To build it yourself in small steps, with every wire and every line explained, begin with
    [Build it yourself, 1: the picture](02a_picture.md), then [2: the wiring](02b_wiring.md) and [3: the game](02c_game.md).

**You need:** the board on USB with **JP2 on JTAG**, an HDMI monitor, and an SD card. Without a card you can play, but the best score is lost. Do [V11](../verilog/11_pong.md), [C15](../c/15_logger.md) and [VC1](01_race.md) first.

## The idea: who does what?

In Pong (V11), the FPGA did everything, also the rules. That was a lot of Verilog for a few rules. Now each side does what it is good at:

| Job | Who | Why |
|---|---|---|
| 25 million dots a second, each with the right colour | **FPGA** | The processor would have about 27 ticks for each dot, and no time for anything else |
| Gravity, crashes, points | **C** | It has to be done only 60 times a second, and rules are easy to write and to change in C |
| The best score in a file | **C** | There is a finished library for files. In Verilog, this would be months of work |

This is how old game consoles worked: a picture chip that knows things like "bird" and "pipe", and a small processor that only says **where** they are.

```mermaid
flowchart LR
    B[Buttons] --> C[C program: the rules]
    C <--> S[(SD card: best score)]
    C -- "where everything is" --> F[FPGA: the painter]
    F -- "picture finished" --> C
    F --> M[Monitor]
```

## The mailbox

The program has to send a lot: the bird, three pipes, the ground and all the text. Separate wires for everything would be hundreds. We have 32.

So each order says first **what it is about**, like an address on a letter:

| Bits 31 to 28 | About | The other bits |
|---|---|---|
| 0 | Bird | Height, and which wing picture |
| 1, 2, 3 | A pipe | Where it is, where its gap begins, how high the gap is |
| 4 | Ground | How far it has moved, and day or night |
| 5 | Text | One letter, and its place on the screen |

The circuit puts each letter into the right box:

```verilog
--8<-- "examples/vc2_flappy/flappy_picture.v"
```

!!! tip "Why does the picture not break?"
    If a pipe moved while it is being drawn, its upper half would be in the old place and its lower half in the new one. Games call this **tearing**. So the painter works with a copy (`now`), and takes over all boxes
    at once in the short pause between two pictures.

## The painter

```verilog
--8<-- "examples/vc2_flappy/flappy_paint.v"
```

- **Layers:** in the `always @(*)` block, the last line that fits wins. So you write from the back to the front: sky, clouds, pipes, ground, bird, text.
- **Clouds are circles:** `cx*cx + cy*cy < 1500` is the rule of Pythagoras. Four of the ready-made multipliers of the chip do this.
- **Three pipes** are three copies of one circuit, `pipe`.
- **The bird** is a small table in `bird.v`, 17 x 12 dots with one hex digit for each colour. You can almost see it in the file. The letters are in `font.v`.

## Part 1: Build the circuit

1. In Vivado, open your starter project. Then **File > Project > Save As**, name `flappy`.
2. In the **Tcl Console**, with your own folder:

    ```tcl
    source ~/fpga/vc2_flappy/add_flappy.tcl
    ```

    Two red messages say that `FREQ_HZ` is missing for `hdmi_clk`. That is all right: it is a signal for the monitor, and no other block uses it as a clock.

3. **Generate Bitstream**. It took about four minutes here. WNS is 2.2 ns, and the chip is 14% full.
4. **File > Export > Export Hardware**, with **Include bitstream**.

## Part 2: The program

1. In Vitis, make a platform `flappy_platform` from the new `.xsa`, with **standalone_stdin** and **standalone_stdout** set to `ps7_uart_1`.
2. Switch on **xilffs**, the library for files, as in [C15](../c/15_logger.md#part-1-switch-on-the-file-library). Build the platform.
3. Make the application:

| Box | Value |
|---|---|
| Name | `my_flappy` |
| Platform | `flappy_platform` |
| Source file | `~/fpga/vc2_flappy/main.c` |

```c
--8<-- "examples/vc2_flappy/main.c"
```

### Why does it feel like flying?

Only two lines do it. `speed_y += 6` is **gravity**: the bird does not just fall, it falls faster and faster. A flap sets the speed to **-100**, no matter how fast the bird was falling. That makes the
short, round jumps.

We count in **sixteenths of a dot**, because 6/16 of a dot is less than one. With whole dots, gravity could only be 0 or 1, and 1 is much too strong. This trick is called **fixed point**, and it needs no decimal numbers.

### The game has four states

You know this from [V7](../verilog/07_lock.md), now in C: ready, playing, falling, over. LD0 to LD3 show which one it is.

## How do you test a game?

Nobody wants to play a thousand times. So a **robot** plays. It looks at the next pipe and flaps when the bird gets near its lower end. This found out on a laptop, in four seconds:

```text
3000 games, 6313572 steps, wrong 0
```

In each step, a second, slower check counted the dots of the bird that lie on a pipe, and compared the answer with `touches`.

The **pictures** were tested without a monitor: the simulator wrote each dot into a file. This is the night scene from that test:

![Night, from the simulator](img/vc2_night.png)

## What you should see

1. Connect the monitor and put **SW0 down**. The bird hovers under "FLAPPY BIRD".
2. Press **BTN0** to start, and again for each flap. BTN1 to BTN3 work too.
3. Each pair of pipes is one point. The gaps get smaller, the pipes get faster, and after 10 points it is **night**.
4. After a crash, you see your score and the best one. "NEW BEST!" means that it is saved on the card.
5. Put **SW0 up** and watch the robot. Its points do not count. On average it got 32, and its best game had 117.

The four digits on the board show the score too.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. **Moon:** make gravity 3 instead of 6. What must you do with the flap, so that you can still play?
2. Change the colours of the bird in `flappy_paint.v`, or its shape in `bird.v`.
3. Make the robot better. When does it crash, and why?
4. Use the [motion sensor](../c/09_level.md) or the [microphone](../c/13_sound.md) instead of a button: flap with a clap!

## If something goes wrong

| What you see | Fix |
|---|---|
| The bird plays alone | SW0 is up: that is the robot |
| `Wrong circuit` in the message | The old circuit is loaded. Choose `flappy_platform` |
| `ff.h: No such file` | xilffs is not switched on, or the platform was not built after it |
| `NOT SAVED` | No card was found at the start. Put it in and start the program again |
| The monitor stays dark | Turn it off and on again, and choose the right input |

## Read more (official)

- RealDigital: [HDMI on the Blackboard](https://www.realdigital.org/doc/189f72e0ee822643d7946fb639754841)
- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)
- [FatFs, the library inside xilffs](https://elm-chan.org/fsw/ff/)

**After this:** [D1: An adder from five gates](../drawing/01_adder.md), circuits without Verilog.

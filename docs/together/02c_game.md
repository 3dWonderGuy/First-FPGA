# Build Flappy Bird yourself, 3: the game in C

**You will make:** the game itself, in five small programs. Each one runs, and each adds one idea.

**You will learn:** how things move and fall in a game, how a crash is found, and how a game knows what is going on.

This is part 3. [Part 1](02a_picture.md) made the picture, [part 2](02b_wiring.md) the wiring.

!!! note "Test status"
    All five programs were compiled for the board, and played for 200,000 pictures each on a laptop with a stand-in for the board (2026-12-30).
    The pictures come from the simulator. The finished game works on a rev D board with a monitor. All five small programs run on the board and send the right orders to the FPGA, but were not yet seen on a monitor or played by hand.

**You need:** the board on USB with **JP2 on JTAG**, an HDMI monitor, and the `.xsa` file from part 2.

## Get ready in Vitis

1. Make a platform `flappy_platform` from your `.xsa`, with **standalone_stdin** and **standalone_stdout** set to `ps7_uart_1`.
2. Switch on **xilffs** for the last step, as in [C15](../c/15_logger.md#part-1-switch-on-the-file-library). Build the platform.
3. Make an application `my_flappy` with this platform, and add the file `~/fpga/vc2_steps/program/p1_place.c`.

For the next programs, make a new application each time (`my_flappy2` ...). Or keep one, and replace the text in the file. **An application may have only one `main`**, so never put two of these files into the same one.

## Program 1: Put things in their place

```c
--8<-- "examples/vc2_steps/program/p1_place.c"
```

![Bird and one pipe](img/vc2_c_p1_place.png)

This is step 5 of part 1 again, but now a program reads the switches. The three important pieces are in every program from now on:

**1. `order`** packs a letter, as in part 2, and puts it into the letter box.

**2. The wait.**

```c
while (Xil_In32(ANSWER) == picture) { }
picture = Xil_In32(ANSWER);
```

The answer changes when a picture is finished. So the program does nothing until then, and runs its loop **exactly once for each picture**. This is the heartbeat of the game. Without it, the loop would run many thousand times a second and the pipe would be only a blur.

**3. Read, think, draw.** Every loop has the same order: read the buttons, work out where everything is, tell the FPGA. Nearly all games in the world have this loop.

**`& 0x1FF`** keeps the lowest 9 bits: only SW0 to SW8. Without it, SW9 would disturb the bits for the wing.

## Program 2: Falling and flying

```c
--8<-- "examples/vc2_steps/program/p2_fly.c"
```

This is the heart of Flappy Bird. Two numbers are enough: **where** the bird is, and **how fast** it moves.

In each picture:

- The speed changes the place: `bird_y += speed_y`.
- Gravity changes the speed: `speed_y += 6`.

That is all of the physics. Follow it with numbers. The bird stands still, and we count in sixteenths:

| Picture | Speed | Moved so far | In dots |
|---|---|---|---|
| 1 | 6 | 6 | 0 |
| 2 | 12 | 18 | 1 |
| 3 | 18 | 36 | 2 |
| 10 | 60 | 330 | 20 |
| 20 | 120 | 1260 | 78 |

Slowly at first, then faster and faster, like a real stone. If you only wrote `bird_y += 5`, it would sink like a lift.

**Why sixteenths?** The first steps are smaller than one dot. In a whole number, 6/16 would be 0, and the bird would never start to fall. So we keep everything 16 times too large, and divide only at the end, when we draw: `bird_y / PART`.

**Why does a flap *set* the speed (`= -100`) and not add to it?** With adding, a bird that falls fast would hardly notice the flap. With setting, every flap feels the same. It is wrong for a real bird, but good for a game. One flap carries it up about 49 dots, in 16 pictures: a quarter of a second.

**Pressed, not held.** `buttons & ~old_buttons` is only true for a button that is down now but was not down in the last picture. In [V5](../verilog/05_button.md) you built this from a flip-flop and an AND. It is the same circuit, written in C.

**Try:** Change 6 to 2, and 100 to 50. This is the moon.

## Program 3: Pipes without end

Three things are new. The rest is the same as before.

```c
--8<-- "examples/vc2_steps/program/p3_pipes.c:17:36"
```

**`struct`** ties together what belongs together: a pipe has a place, a beginning of the gap and its height. Then `pipes[3]` is a row of three such things, and one loop handles all of them.

**`rand() % n`** gives a random number from 0 to n - 1. With the numbers here, at least 50 dots of pipe stay above and below the gap.

```c
--8<-- "examples/vc2_steps/program/p3_pipes.c:73:79"
```

![Three pipes](img/vc2_c_p3_pipes.png)

**There are only three pipes in the whole game.** When one has left on the left side, it goes to the end of the row on the right and gets a new gap. They are 240 dots apart, so the row is 3 x 240 = 720 dots long. That is longer than the screen with 640, and so you never see one jump.

Using a few things again and again, instead of making new ones, is very common in games. In an FPGA there is no other way: there are three pipe circuits, and you cannot make a fourth while it runs.

**Why `x > 1023`?** At the start, the third pipe is far on the right. The letter has only 10 bits for the place. Without this line, the extra bit would fall into the number next to it, and the gap would be wrong.

## Program 4: Crashes and points

The new functions:

```c
--8<-- "examples/vc2_steps/program/p4_crash.c:52:83"
```

**`touches`: think the other way round.** "Do they touch?" is hard to say. "Do they *not* touch?" is easy:

- The bird has not reached the pipe yet (its right side is left of the pipe), or
- it is already past it (its left side is right of the pipe).

If one of them is true, there is no crash. Only otherwise do we look at the height: above or below the gap means crash.

```text
         |pipe|              bird not there yet:  150 + 34 <= x
         |____|              bird past it:        150 >= x + 68
  bird>
          ____               between: only the gap is safe
         |    |
```

**The 3 everywhere** makes the bird a little smaller for the crash than on the screen. If the tip of a wing touched a pipe and the game ended, you would shout "that was not a crash!". Good games are a little too kind.

**`counted`:** A pipe that is past the bird is past it in every later picture too. Without `counted`, one pipe would give 60 points a second.

**`play`** is one step of the game, and it only gives back one answer: crashed or not. The main program is then short:

```c
--8<-- "examples/vc2_steps/program/p4_crash.c:110:117"
```

**`digits`:** The display shows one digit for each 4 bits. So 1234 must become `0x1234`. `n % 10` is the last digit, `n / 10 % 10` the one before.

## Program 5: A whole game

Now it feels like a game: a title, text, and a pause after the crash.

![Ready, playing, over](img/vc2_c_three.png)

First the text:

```c
--8<-- "examples/vc2_steps/program/p5_states.c:24:33"
```

A letter is only a number: `F` is 70. This numbering is called ASCII. Our font begins with number 32, the space, so we send `line[i] - 32`. `row * 20 + i` is the place on the screen. The row is filled with spaces first, and this also wipes away the old text.

Then the **states**:

```mermaid
stateDiagram-v2
    [*] --> READY
    READY --> PLAYING: button
    PLAYING --> OVER: crash
    OVER --> READY: button, after a short pause
```

```c
--8<-- "examples/vc2_steps/program/p5_states.c:109:166"
```

The same button means something else in each state: start, flap, or go on. Without states, you would need many `if` lines that disturb each other. With them, each `case` thinks only about its own moment. You did the same with the [lock in V7](../verilog/07_lock.md), as a circuit.

**Why wait for 40 pictures in OVER?** At the moment of a crash, everybody is still pressing the button. Without the pause, "GAME OVER" would be gone before you can read it.

**Why `srand` with the time?** `rand` is not really random: it gives the same row of numbers each time. `srand` chooses where it begins. The clock in the processor counts hundreds of millions of ticks a second, and nobody presses the button at exactly the same tick.

## The last step: the finished game

[`main.c` of VC2](02_flappy.md#part-2-the-program) is program 5 with some extras. You can add them yourself, one after another. This is a good order:

| Extra | How |
|---|---|
| The wing moves | `wing = waited / 5 % 3`, and send `wing << 9` with the bird |
| The ground moves | Add the speed to `moved`, and send `moved / PART & 31` with order 4 |
| Night | Bit 8 of order 4: `(score / 10 % 2) << 8` |
| It gets harder | A smaller `gap` and a larger speed, both from `score` |
| The bird falls down after a crash | A fourth state, FALLING: call only `fall()` until it reaches the ground |
| The robot | Flap when the bird is near the lower end of the next gap |
| The best score on the card | `f_mount`, `f_open`, `f_read`, `f_write`, `f_close`, as in [C15](../c/15_logger.md) |

Then compare your version with `main.c`. Yours may look different, and that is fine.

This is temporary. To keep your game, see [Keep a program after power-off](../store/index.md).

## How to plan your own game

What you did here works for each project with a picture:

1. **Take it apart.** What is a picture, what is a rule?
2. **Show something**, even if it is ugly. A yellow box is enough.
3. **Move it with switches.** So you know that the circuit is right before there is any program.
4. **Make a list of what the program must send**, and give each thing its bits.
5. **Let the program do what your fingers did.**
6. **Add one rule at a time**, and play after each one.

## If something goes wrong

| What you see | Fix |
|---|---|
| `XPAR_GPIO_FLAPPY_BASEADDR` undeclared | The GPIO block has another name in the drawing: [part 2, step 7](02b_wiring.md#7-give-it-its-name) |
| `multiple definition of main` | Two program files are in one application |
| It is night, and nothing moves | The program is not running. The boxes still have their first value |
| Everything stands still, but the picture is there | The program waits forever: `ANSWER` is not connected. Check the wire from `answer` |
| The bird jumps to the top with one press | You use `buttons` and not `pressed` |

## Read more (official)

- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)
- [FatFs, the library for files](https://elm-chan.org/fsw/ff/)

**Back to:** [VC2: Flappy Bird](02_flappy.md)

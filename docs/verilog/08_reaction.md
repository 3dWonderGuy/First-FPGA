# V8: The reaction game

**You will make:** a game. Wait for the lights, press as fast as you can, and read your time in milliseconds.

**You will learn:** how to plan a bigger design from blocks you already have, where a circuit gets a surprise from, and how to measure time exactly.

!!! note "Test status"
    A simulated player with a known reaction time played 30 games: every time was measured exactly. Timing is met. The game works on
    a rev D board (2026-12-30).

**You need:** only the board and Vivado. Do [V7](07_lock.md) first, for state machines.

## Plan it first

Start with the states, as in V7:

```mermaid
stateDiagram-v2
    direction LR
    [*] --> IDLE
    IDLE --> WAIT: press
    WAIT --> GO: time is over
    WAIT --> EARLY: press
    GO --> DONE: press
    DONE --> WAIT: press
    EARLY --> WAIT: press
```

Then ask what is needed, and what is already there:

| Needed | From |
|---|---|
| A clean button | `button.v`, V5 |
| A tick every millisecond | The counter from V4 |
| A stopwatch in decimal | Four times `decimal_digit.v`, V6 |
| Numbers to read | `display.v`, V6 |
| The rules of the game | **New:** `game.v` |

Only one block is new. That is why small, tested blocks are worth the work.

## Part 1: The rules

Make a project named `my_reaction`, and create `game`:

```verilog
--8<-- "examples/v8_reaction/game.v"
```

### Where does the surprise come from?

A circuit always does exactly the same. If the wait were always 3 seconds, you would soon learn it. So where can luck come from?

**From you.** `chance` counts all the time, 100 million steps a second. When you press the button, the circuit looks at it. You cannot choose
the millionth of a second in which you press, so nobody knows the number. It becomes a wait between 1 and 5 seconds.

### Why are there two wires for one button?

`button.v` waits for 10 ms until the button is steady. That is fine for starting. But for measuring, everybody would be 10 ms too slow!

| Wire | Good | Bad | Used for |
|---|---|---|---|
| `start` | Never counts double | 10 ms late | Starting a game |
| `hit` | At once | Comes again when the button bounces | Stopping the watch |

The bounces after `hit` do no harm, because then the state is already `DONE`. This is a typical trade in real designs: **fast or sure**. Here you can have both, as each one
is used where it fits.

### The small rules that make it fair

- After a game, there is half a second in which a new game cannot start. Otherwise the same press that stops the watch would also start the next game.
- If you hold the button down when the lights come on, that counts as too early.
- At 9999 the watch stops, or it would go round to 0 and give a sleeping player a great time.
- The best time starts at 9999, so your first game is always a record.

Did you think of all of these? Nobody does at first. Drawing the states and asking "what if somebody presses *here*?" for each one is how you find them.

## Part 2: Put it together

Add `button.v`, `display.v`, `digit_to_segments.v` and `decimal_digit.v`, and create `game_top`:

```verilog
--8<-- "examples/v8_reaction/game_top.v"
```

- `{10{go}}` makes ten copies of one wire, one for each light.
- `a ? b : c` one after another is a list of choices: the first one that is true wins.

Add `pins.xdc` (**constraints**) and `game_test.v` (**simulation source**) from
[examples/v8_reaction](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v8_reaction).

## Part 3: Simulate a player

How do you test a measuring tool? With something you **know**. The simulated player presses after a chosen time, with a bouncing button. Then the test compares the result with
the chosen time.

```text
30 games. The wait was between 987 and 4997 ms
0 wrong
```

It also cheats: it presses too early, holds the button down, and falls asleep. (987 is less than 1000 because the test starts its watch a little after the press.)

![Two games: 1448 and 495 milliseconds](img/v8_waves.png)

These are two games. `state` goes 1 (wait), 2 (go), 3 (done). The first time is 1448, and it becomes the `best`. The second is 495, so `best` changes. The two waits
have different lengths.

## Part 4: Build and load it

**Generate Bitstream**, look at **WNS** (here 4.0 ns), and load it as in [V1](01_switches.md#part-5-build-it-and-load-it).

The whole game uses 143 LUTs. That is 1 % of the chip.

## What you should see

1. Put **SW0** down. Press **BTN0** and let go. The display goes dark.
2. Wait until **all ten lights** turn on. Then press **BTN0** as fast as you can.
3. The display shows your time. 0243 means 243 milliseconds, about a quarter of a second. Most people need 200 to 300.
4. **LD10** is **green** if this was your best time so far.
5. Press again for the next game. Push **SW0** up to see your best time.

If you press too early, LD10 turns **red**. Press again to start a new game.

This is temporary, and turning the board off also deletes your best time. To keep the game, see [Keep a program after power-off](../store/index.md).

## The same game in C

You may have made this game in [C6](../c/06_reaction.md). Which way is better?

| | C | Verilog |
|---|---|---|
| Writing it | Shorter, reads like a story | You plan states and blocks |
| Text and big numbers | Easy | Hard work |
| Changing it | Seconds | A new build, some minutes |
| When does it see the press? | When the program looks the next time | At the next clock tick, always |
| Doing other things too | They slow each other down | They never disturb each other |

For this game, both are good enough: people are slow. But if you measure something that takes a millionth of a second, or watch 50 wires together, the circuit wins. On this chip
you can use both, and let each do what it is good at. See [Circuit and C together](../guide5_circuit_and_c/README.md).

## Now try this

1. A time below 100 ms is luck, not reaction. Make it count as too early.
2. BTN1 sets the best time back to 9999.
3. **Two players:** BTN0 against BTN3. Who is first? What if both press in the same tick?
4. Show the average of the last four games. Hint: divide by 4 with `>> 2`. Why is this harder with decimal digits?

## If something goes wrong

| What you see | Fix |
|---|---|
| A new game starts at once after the last | The half second of rest is missing |
| Always red | You still hold the button when the lights come on |
| Every time is about 10 ms too long | You stop the watch with `start` and not with `hit` |
| The wait is always the same | `chance` must count all the time, not only in one state |

## Read more (official)

- RealDigital: [Project 12: A reaction time monitor](https://www.realdigital.org/doc/78c2708ced4f4c2d732dff4dc946b3ae), the same idea as an exercise
- RealDigital: [The design of state machines](https://www.realdigital.org/doc/fc26cf6e35d2a61c6e2871dd9be9e21a)

**Next:** [V9: Fading lights](09_fade.md)

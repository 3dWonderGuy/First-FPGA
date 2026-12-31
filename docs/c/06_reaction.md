# C6: Reaction game

**You will make:** wait for the lights, then press as fast as you can. It shows your time and your best score.

**You will learn:** measuring time, and putting earlier pieces together into one program.

!!! note "Test status"
    Run on a rev D board on 2026-12-29. Start, "Too early!" and scoring all work with the space bar. BTN4 is still to be tested by hand.

## Make it

Follow the same clicks as [C1](01_buttons/README.md), steps 1 to 7, with these changes:

| Box | Value |
|---|---|
| Name | `my_game` |
| Platform | `platform` |
| Source file | `~/fpga/c06_reaction/main.c` |

## What you should see

```text
Press BTN4 or space to start
Wait for the lights...
243 ms. Best: 243 ms
```

The number above is only an example. Press before the lights and you get
`Too early!`.

## The code

```c
--8<-- "examples/c06_reaction/main.c"
```

## How it works

- **`XTime_GetTime`** reads a counter that never stops. Taking the time twice and
  subtracting gives how long something took.
- The wait must be hard to guess. The exact moment **you** press start is used
  to choose it, between 1.5 and 4.5 seconds.
- **`continue`** jumps back to the start of the loop.
- BTN4 gives a fairer time than the space bar, which has to travel through USB.

## Now try this

1. Turn LD8 green for a new best time and red for "too early".
2. Play five rounds and print the average.
3. Make it two players: BTN4 against BTN5.

## If something goes wrong

| What you see | Fix |
|---|---|
| The space bar does nothing | Click inside the serial tab first |
| It says "Too early!" at once | You pressed again before the lights |

## Why it is done this way

- **Why a random wait.** With a fixed wait you would learn the rhythm and press
  without looking.
- **Why read a timer instead of counting loops.** The speed of a loop changes
  when you change the code. The timer's speed does not.

## Read more (official)

- RealDigital: [Timer circuits](https://www.realdigital.org/doc/8cfcb505117c049c18d31fa4287285ef)
- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)

Next: [C7: Remember a number](07_save.md)

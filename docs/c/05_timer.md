# C5: Two things at once

**You will make:** LD0 blinks by itself while the main program is busy doing something slow.

**You will learn:** timers and interrupts. An interrupt makes the processor stop for a moment, do a small job, and carry on.

!!! note "Test status"
    Run on a rev D board on 2026-12-29. The timer was exact: 12 flips every 3 seconds. LD0 is still to be confirmed by eye.

## Make it

Follow the same clicks as [C1](01_buttons/README.md), steps 1 to 7, with these changes:

| Box | Value |
|---|---|
| Name | `my_timer` |
| Platform | `platform` |
| Source file | `~/fpga/c05_timer/main.c` |

## What you should see

LD0 blinks twice a second without stopping, and every 3 seconds you get a message:

```text
The timer blinks LD0. main() is free.
main() woke up. LD0 flipped 12 times
main() woke up. LD0 flipped 24 times
```

## The code

```c
--8<-- "examples/c05_timer/main.c"
```

## How it works

- With `usleep`, the program can do nothing else while it waits. A **timer**
  counts by itself, in hardware.
- When it reaches zero, the processor jumps to **`on_timer`**, then goes back to
  what it was doing.
- **`volatile`** tells the compiler that `flips` can change at any moment.
- Keep interrupt functions **short**. Do not print or sleep in them.

## Now try this

1. Change `BLINKS_PER_SECOND` to 5.
2. Make LD1 blink at half the speed of LD0. Hint: use another bit of `flips`.
3. Make a clock: count seconds in the interrupt and print them in `main()`.

## If something goes wrong

| What you see | Fix |
|---|---|
| LD0 does not blink | Check that `XScuTimer_EnableInterrupt` comes before `XScuTimer_Start` |
| It blinks once, then stops | The interrupt must be cleared: `XScuTimer_ClearInterruptStatus` |

## Why it is done this way

- **Why not just use `sleep`.** While the processor sleeps it can do nothing else.
  A timer is separate hardware that keeps counting and taps the processor on the shoulder.
- **Why keep the interrupt function short.** The main program is frozen until it returns.

## Read more (official)

- RealDigital: [Timers in microprocessor systems](https://www.realdigital.org/doc/e970e217a1d90e783b9b07d57a078833)
- RealDigital: [Timer circuits](https://www.realdigital.org/doc/8cfcb505117c049c18d31fa4287285ef)
- RealDigital: [Exceptions and interrupts](https://www.realdigital.org/doc/8b750b01bd4c6e2d2f217eb835fd8ee7)
- RealDigital: [Interrupt controller](https://www.realdigital.org/doc/87be521204ed2c4447d567b666961ce8)

Next: [C6: Reaction game](06_reaction.md)

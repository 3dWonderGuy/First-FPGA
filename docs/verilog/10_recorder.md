# V10: The recorder

**You will make:** a recorder. Tap a rhythm on a button, and the board plays it back on a light. With SW0 up, it becomes a slow-motion camera that shows how a button
really bounces.

**You will learn:** how to use the memory inside the chip.

!!! note "Test status"
    The simulation made 10 random recordings and compared every sample when playing them back, with 0 wrong. Timing is met. On a rev D board, it
    plays a tapped rhythm back correctly (2026-12-30).

**You need:** only the board and Vivado. Do [V7](07_lock.md) first, for state machines.

## The idea

A flip-flop remembers one bit. For 8192 bits, you would need 8192 flip-flops, more than a quarter of all that this chip has.

For big amounts, the chip has special **memory blocks** (block RAM). They are much smaller for each bit, but there is a price: you can reach only **one place at a time**. Think of a
street with numbered houses:

| Word | Meaning |
|---|---|
| **Address** | The number of the house |
| **Write** | Put something into this house |
| **Read** | Look at what is in this house. The answer comes **one tick later** |

A recorder is then simple: look at the button again and again, and put each answer into the next house. To play, walk down the same street and look.

## Part 1: The memory

Make a project named `my_recorder`, and create `memory`:

```verilog
--8<-- "examples/v10_recorder/memory.v"
```

- `reg data [0:2**BITS-1];` has the brackets **after** the name. That makes it many separate places. `2**13` is 2 to the power of 13, which is 8192.
- You did not write "use a memory block" anywhere. Vivado sees this way of writing and understands. This works only if reading waits for the clock,
  because the real blocks do that too.

Check it after the build: **Reports**, **Utilization**. It must say 1 at **RAMB18**. If you see thousands of flip-flops or LUTs there, the memory was not understood.

## Part 2: The recorder

Add `button.v` from V5 and the display files from V6, and create `recorder`:

```verilog
--8<-- "examples/v10_recorder/recorder.v"
```

### One circuit, two speeds

| SW0 | One look every | 8192 looks last | Played back |
|---|---|---|---|
| **down** | 1 millisecond | 8.2 seconds | At the same speed |
| **up** | 0.1 microsecond | 0.8 **milliseconds** | **10,000 times slower** |

The two speeds use the same circuit. Only the number of ticks between two looks is different.

### Why not use the button block here?

`button.v` hides the bounce. That is its job. But here we **want** to see it, so BTN0 goes only through the flip-flops that make it follow the clock.

But when does a recording start? A bounce must not start a new one. So there is a rule: a press is new only if nothing has changed for 10 ms before it. That
is `is_quiet`.

Add `pins.xdc` (**constraints**) and `recorder_test.v` (**simulation source**) from
[examples/v10_recorder](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v10_recorder).

## Part 3: Simulate

```text
10 recordings played back, 0 wrong
```

![A normal recording and a fast one](img/v10_waves.png)

On the left, `tap` is recorded and played back at the same speed. On the right, `sw` is up: the recording is short, and playing it takes longer. `light` shows the same
pattern, only stretched.

!!! tip "A mistake in the test"
    At first this test said "6 wrong". The circuit was right! The test let go of the button in the very last tick of the recording, and the circuit counted that
    change too. When a test fails, ask both questions: is the circuit wrong, or is the test wrong?

## Part 4: Build and load it

**Generate Bitstream**, look at **WNS** (here 4.5 ns), and load it as in [V1](01_switches.md#part-5-build-it-and-load-it).

## What you should see

**The rhythm recorder:**

1. Put **SW0** down.
2. Tap a rhythm on **BTN0**. The first tap starts the recording. **LD1** is on while it records, and the display counts the milliseconds.
3. After about 8 seconds, LD1 turns off.
4. Press **BTN1**. **LD2** turns on, and **LD0** plays your rhythm.

**The slow-motion camera:**

1. Push **SW0** up, and wait a moment.
2. Press **BTN0** once. The recording is over in less than a thousandth of a second.
3. The display shows how many **extra** changes there were. **0** is a clean press. 2, 4 or more means that it bounced.
4. If it is not 0, press **BTN1** and watch **LD0** closely at the beginning. Each blink is one bounce. The number on the display counts tenths of a microsecond.

RealDigital writes that the buttons on this board typically bounce one to several times, for some microseconds. In slow motion, 5 microseconds become
50 milliseconds: a short flicker. If you always get 0, press very slowly or at the edge of the button.

This is temporary, and so is the recording. To keep the circuit, see [Keep a program after power-off](../store/index.md).

## Why not Vivado's own instrument?

Vivado can build a measuring instrument into your circuit: **Set Up Debug**, also called **ILA** (integrated logic analyzer). It works just like this recorder: a memory that
stores what your wires do.

But with the free **BASIC** licence, Vivado 2026.1 stops with the message *This license doesn't cover the feature*. So if a guide on the internet uses the ILA and yours does not work,
this is the reason. For most problems, the simulation is the better place to look anyway.

## Now try this

1. Play in a loop, until you press BTN1 again. Which rule must change?
2. Record 65 seconds. How many address bits do you need? Look at how many memory blocks it uses then.
3. **Record all four buttons:** the memory needs four bits in each place, `reg [3:0] data [...]`.
4. Play backwards. Hint: only `place` changes.

## If something goes wrong

| What you see | Fix |
|---|---|
| Everything is played one step too late | Reading takes one tick. In a fast circuit you must wait for it |
| The build uses thousands of LUTs | You read without a clock: `assign out = data[address];` |
| It starts again and again by itself | A bounce starts a new recording. `is_quiet` is missing |
| It plays nothing | Is `write` off while playing? Otherwise you write over your recording |

## Read more (official)

- AMD: [How to write a memory so that Vivado understands it](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/RAM-HDL-Coding-Techniques)
- RealDigital: [Letters from a block RAM](https://www.realdigital.org/doc/93562a1dd6587887f4265d6ecac23929), which uses the same memory for text on a screen
- RealDigital: [Switch bounce](https://www.realdigital.org/doc/49c53dbf5b54b73f393d18a87f7c3fe0)

**Next:** [V11: Pong on a monitor](11_pong.md)

# C13: Sound meter

**You will make:** clap or talk, and the ten LEDs jump up. The display remembers the
loudest moment.

**You will learn:** how a circuit grows, and how sound becomes a number.

!!! note "Test status"
    Built in the Vivado window and run on a rev D board on 2026-12-30. The circuit
    gave the right loudness in simulation. On the board, a quiet room reads 24 to 39
    and lights no LED. A clap makes the LEDs jump.

The program shows loudness only. It does not record or send any sound.

## The idea

Sound is air pushing back and forth, thousands of times a second. The microphone
turns this into the simplest signal there is: **only ones and zeros, 2.5 million a second.**

| Air | Bits |
|---|---|
| Silence | `10101010`, half ones |
| Pushed in | `11101110`, more ones |
| Pulled out | `00010001`, more zeros |

**Why not send normal numbers?** One wire is cheap, and a bit cannot be disturbed as
easily as a tiny voltage. The work moves to the other side: we must average the bits.

**Why can't C do this?** It would have to catch a bit every 400 nanoseconds and never miss
one. The FPGA does it without effort and gives C one number, 38 times a second.

## Part 1: Make the circuit bigger

You need [the starter circuit](../starter/README.md) as a Vivado project.

1. Open it, then **File > Project > Save As** and call it `sound`. **Why a copy?** If
   something breaks, your working circuit is still there.
2. Get the folder [examples/sound](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/sound).
   On the computer used here it is `~/fpga/sound`.
3. In the **Tcl Console**, type this with your own folder:

    ```tcl
    source ~/fpga/sound/add_sound.tcl
    ```

    ![The bigger drawing](img/sound_drawing.png)

    It adds two blocks and two pins: `sound_level` (our Verilog) and `gpio_sound` (the
    mailbox C reads). Open the **Address Editor**: the new block is at `0x4125_0000`
    and the old addresses did not move. That is why your earlier programs
    also work with this circuit.

4. **Generate Bitstream**, then **Export Hardware** with **Include bitstream**.
5. In Vitis, make a platform called `sound_platform` from the new `.xsa`. Set
   stdin and stdout to `ps7_uart_1`, as before.

## Part 2: The program

Use the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_sound` |
| Platform | `sound_platform` |
| Source file | `~/fpga/c13_sound/main.c` |

```c
--8<-- "examples/c13_sound/main.c"
```

## The circuit

```verilog
--8<-- "examples/sound/sound_level.v"
```

## Why it works

- **Why the microphone needs our clock.** It has no clock of its own. Each tick asks
  for the next bit, so both sides always agree on the moment.
- **Why two steps in `sync`.** The bit can change exactly while we look at it, and
  then a register can hang between 0 and 1 for an instant. The second register gives it
  time to settle. Do this for every outside signal.
- **Why subtract the average.** A microphone is never exactly in the middle. That
  offset is not sound, because it does not move.
- **Why each LED needs 1.6 times more.** Your ears work in multiplications. A
  whisper and a shout differ by hundreds of times. With equal steps, talking would
  light one LED and only a scream would light the rest.
- **Why the bar sinks slowly.** A clap lasts a few hundredths of a second, too short
  to see well.
- **Why the odd `X_INTERFACE_IGNORE` line.** Vivado guesses meaning from names. It saw
  `mic_clk` and wanted a clock speed, with a critical warning. This line says: just a wire.

## Now try this

1. Clap twice to turn LD10 on and off.
2. Change `FIRST_LED` until a quiet room shows no LEDs.
3. Use the colour LEDs: green for quiet, red for loud.

## If something goes wrong

| What you see | Fix |
|---|---|
| `XPAR_GPIO_SOUND_BASEADDR` undeclared | The app uses `starter_platform`. Choose `sound_platform` |
| LEDs always on | The room is louder than ours. Make `FIRST_LED` bigger |
| Nothing ever changes | The starter circuit is loaded, not the sound circuit |

## Read more (official)

- RealDigital: [Pulse width and pulse density modulation](https://www.realdigital.org/doc/333049590c67cb553fc7f9880b2f79c3), the signal the microphone uses
- RealDigital: [Audio recorder and player](https://www.realdigital.org/doc/cb8179eb3d887abc0a1cafccf15f9db5), a harder project with the same parts

Next: [C14: A picture on a screen](14_hdmi.md)

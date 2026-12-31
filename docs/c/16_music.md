# C16: Music

**You will make:** the switches become a small keyboard. Each one plays a note on the
headphone output. A button plays a tune.

**You will learn:** how a pin that can only be 0 or 1 makes a smooth sound.

!!! note "Test status"
    Built in the Vivado window and run on a rev D board on 2026-12-30. The board counted
    the right number of waves for all eight notes, and the simulated wave is a clean sine.
    A switch shows its pitch on the display.
    **Nobody has listened to it yet**: we had no headphones.

**You need:** headphones or a small speaker with its own amplifier, on the board's audio output.

!!! warning "Protect your ears"
    Do not put the headphones on yet. Start the program, press a switch and listen from
    a distance. Then choose the volume with BTN1 and BTN2.

## The idea

Sound is air that moves back and forth. A steady note is a smooth wave, and the number of
waves a second is the **pitch**: 440 a second is the note A.

A headphone output should follow that wave, with many levels between low and high. But our
pin knows only 0 and 1. The trick is speed: we send 6.25 million of them a
second. The headphones and your ears are far too slow to follow, so they take the
**average**.

| What the pin sends | Average | The wave is |
|---|---|---|
| `0101 0101` | half | in the middle |
| `1110 1111` | nearly all ones | high |
| `0001 0000` | nearly all zeros | low |

It is the [microphone](13_sound.md) backwards, and the
[colour lights](10_colour.md) use the same idea for brightness.

## Part 1: Make the circuit bigger

1. In Vivado, open the starter, [sound](13_sound.md) or [HDMI](14_hdmi.md) project. Then
   **File > Project > Save As**, and call it `music`.
2. Get the folder [examples/tone](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/tone).
   On the computer used here it is `~/fpga/tone`.
3. In the **Tcl Console**, type this with your own folder:

    ```tcl
    source ~/fpga/tone/add_tone.tcl
    ```

4. **Generate Bitstream**, then **Export Hardware** with **Include bitstream**.
5. In Vitis, make a platform called `music_platform` from the new `.xsa`. Set stdin
   and stdout to `ps7_uart_1`.

![The circuit with the headphone blocks](img/music_drawing.png)

This is the HDMI project with two more blocks: `tone_player`, and `gpio_tone`, the mailbox where
C writes the note.

## Part 2: The program

Use the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_music` |
| Platform | `music_platform` |
| Source file | `~/fpga/c16_music/main.c` |

```c
--8<-- "examples/c16_music/main.c"
```

## What you should see and hear

For the first 8 seconds it is silent, while the board checks its own notes. The Serial
Monitor shows:

```text
Music. Checking the notes without sound
Note 0: want 261.6, counted 261 waves in a second
Note 1: want 293.7, counted 294 waves in a second
Note 2: want 329.6, counted 329 waves in a second
Note 3: want 349.2, counted 350 waves in a second
Note 4: want 392.0, counted 392 waves in a second
Note 5: want 440.0, counted 440 waves in a second
Note 6: want 493.9, counted 494 waves in a second
Note 7: want 523.3, counted 523 waves in a second
Ready. SW0 to SW7 = notes, BTN0 = tune
```

Then:

**You hear it in the left ear only.** On this board, the right side is not connected to the
chip: its input ends at a small solder point (J15). See page 8 of the
[circuit drawing](https://www.realdigital.org/downloads/bfea4bfc8ec2d05539fc8e2fa9cd66aa.pdf).

- **SW0 to SW7** play C, D, E, F, G, A, B and a high C. The display shows the pitch.
- **BTN0** plays a tune, and **BTN3** stops it after the current note.
- **BTN1** is quieter, **BTN2** is louder.

No headphones? The lights, the display and the counted waves still show that it works.

## The circuit

```verilog
--8<-- "examples/tone/tone_player.v"
```

## Why it works

- **Why the circuit makes the wave, not C.** The pin needs a new bit every 160
  nanoseconds, without one late. C only says which note, a few times a second.
- **Why a table.** Working out a sine wave takes many steps. Looking up a ready number takes
  one. One quarter is enough, because the rest is the same shape mirrored.
- **Why a bigger step is a higher note.** Think of a clock hand that jumps 97,656 times
  a second. With bigger jumps, it goes around more often. This is how
  many music machines make their notes.
- **Why the volume changes slowly.** A sudden jump in a wave is a click. Our circuit
  takes a few thousandths of a second instead.
- **Why the pitch stays when a note stops.** The wave has to keep moving while it fades out.
- **Why these numbers.** From one note to the same note higher, the pitch doubles: 261.6 and 523.3 are
  both C. There are 12 equal steps in between, each about 6 % higher.

## Now try this

1. Write your own tune in `tune`.
2. Choose the pitch with the thumbwheel.
3. Harder: play two notes together. Add two waves in the circuit before the volume.

## If something goes wrong

| What you notice | Fix |
|---|---|
| No sound, but the display shows a pitch | Press BTN2 a few times. Check the plug. The volume may also be off on your speaker |
| Sound in the left ear only | That is normal on this board |
| The counted waves are wrong | The processor block does not give 100 MHz on FCLK_CLK0 |

!!! warning "Keep Pmod JA empty with this circuit"
    The circuit also sends the sound to chip pin F16. That is pin 1 of Pmod JA, not the right ear.

## Read more (official)

- RealDigital: [Circuit drawing of the board](https://www.realdigital.org/downloads/bfea4bfc8ec2d05539fc8e2fa9cd66aa.pdf), page 8
- RealDigital: [Audio recorder and player](https://www.realdigital.org/doc/cb8179eb3d887abc0a1cafccf15f9db5), a bigger project with the microphone and this output

Next: [C17: Servo](17_servo.md)

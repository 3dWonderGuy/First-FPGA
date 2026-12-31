# V13: Record your voice

**You will make:** a sound recorder. It records 6.7 seconds with the microphone on the board, draws your voice on the monitor, and plays it back: normally, slowly or backwards.

**You will learn:** how sound becomes numbers and numbers become sound, and how several finished blocks become one bigger machine.

!!! note "Test status"
    In the simulation, a made-up microphone heard a tone: 64 of 64 waves were recorded, the loudness was right, and every sample was played back
    correctly forwards, backwards and slowly. Timing is met. Loaded on a rev D board on 2026-12-30 without errors, but not tried
    with a real voice yet. The microphone ([C13](../c/13_sound.md)) and the screen block ([V11](11_pong.md)) each work on the board in other projects.
    **Nobody has listened to it yet:** there were no headphones for the test.

**You need:** the board, Vivado and an HDMI monitor. Headphones are nice to have. Do [V10](10_recorder.md), [V11](11_pong.md) and [V12](12_photo.md) first.

## The idea

Sound is air pressure that goes up and down very quickly. If you measure the pressure often enough and write down the numbers, you have recorded the sound. Each number is called
a **sample**. To play it, you go through the numbers at the same speed.

```mermaid
flowchart LR
    mic["microphone.v"] -- "9766 numbers a second" --> voice["voice.v"]
    voice <--> mem["sound_memory.v"]
    voice --> speaker["speaker.v"]
    voice -- "colours" --> screen["screen.v"]
```

**How long can it record?** The memory has place for 65,536 samples. At 9766 a second, that is 6.7 seconds.

**Why 9766 a second?** To catch a tone, you need more than two samples for each of its waves. So we can record tones up to about 4900 waves a second. That is enough for speech, about like a
telephone. A CD takes 44,100 samples a second. With that, our memory would be full after 1.5 seconds.

## Part 1: The microphone

Make a project named `my_voice`, and create `microphone`:

```verilog
--8<-- "examples/v13_voice/microphone.v"
```

The microphone sends only ones and zeros, 2.5 million a second. **Many ones mean high pressure, many zeros mean low pressure.** You know this trick from the dimmer in [V9](09_fade.md): there it made brightness, here it means loudness.

So we could count the ones in each group of 256 bits. The three running sums do the same thing, but smoother: each number also looks a little at its neighbours, so there is less noise.
[C13](../c/13_sound.md) uses the same filter.

**Why subtract an average?** A real microphone is never exactly at zero in silence. Its number sits a bit too high or too low. The slow average finds that place, and what is left is the sound.

## Part 2: The speaker

```verilog
--8<-- "examples/v13_voice/speaker.v"
```

This is the opposite way: a number becomes ones and zeros, millions of times a second. The headphones are too slow to follow each one, so they feel only the average.

## Part 3: The memory

```verilog
--8<-- "examples/v13_voice/sound_memory.v"
```

65,536 places are too long for one row of memory blocks (see [V12](12_photo.md#part-2-a-memory-that-is-already-full)). So there are two memories: one for the even places
and one for the odd ones. The lowest bit of the address says which one.

## Part 4: Record, play and draw

```verilog
--8<-- "examples/v13_voice/voice.v"
```

Most of it is old: the states are from V10, asking early is from V12, and painting is from V11. New are these:

- **The microphone gives the rhythm.** A new sample comes 9766 times a second, also while playing. So the same `ready` moves both, and the speed is always right.
- **Backwards is one line:** `address = back ? ~place : place;`. If you turn all bits of a number round, 0 becomes the last place, 1 the one before it, and so on.
- **Slowly** means moving on only at every second `ready`. Then each wave takes twice as long, so your voice also becomes **deeper**.
- **Zoom:** a normal voice uses only a small part of the range. The circuit remembers the loudest sample, and makes everything up to 16 times larger. For the numbers 2, 4, 8 and 16, that only
  means shifting the bits.
- **The picture:** 65,536 samples do not fit on 640 dots. So each column shows the **loudest** of 128 samples. Every sound program draws it this way.

## Part 5: Put it together

```verilog
--8<-- "examples/v13_voice/voice_top.v"
```

Add `button.v` from V5, `screen.v`, `tmds_encode.v` and `tmds_send.v` from V11, and `pins.xdc` (**constraints**) and `voice_test.v` (**simulation source**) from
[examples/v13_voice](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v13_voice).

Look at this file: it has almost no logic. It only connects blocks. That is how big circuits are made.

## Part 6: Simulate

```text
Recorded: 64 waves (64 expected), loudest 12794, then 3204
Played forwards, backwards and slowly: 0 wrong
```

Click **Run All**. The test needs about 15 seconds. It builds a microphone that hears a tone, and makes the tone four times quieter after half of the time. This is the picture that the circuit drew:

![Orange is already played, green comes next, and the right half is quieter](img/v13_playing.png)

## Part 7: Build and load it

**Generate Bitstream**, and load it as in [V1](01_switches.md#part-5-build-it-and-load-it). The sound uses 32 of the 50 memory blocks, and the picture half a block.

## What you should see

1. Connect the monitor and choose its HDMI input. You see a dark blue field in a grey frame.
2. Press **BTN0** and speak, not too far from the board. **LD1** is on, a red square appears, and the picture grows from left to right.
3. Speak a few words with pauses, or clap. **Loud parts are tall, pauses are flat.**
4. After 6.7 seconds it stops by itself.
5. Press **BTN1** to play. **LD2** is on, and a white line runs through your picture. What it has passed turns orange.

| Switch up before you press BTN1 | What happens |
|---|---|
| **SW0** | Backwards: the line runs from right to left |
| **SW1** | Half the speed, 13.4 seconds |

The first small bump on the left is often the click of the button itself.

!!! warning "With headphones"
    Put them into the audio jack, but **not on your ears** at first. Play once, hold them close, and put them on only if it is not too loud. The sound comes only on the
    left side. The monitor stays silent, because our HDMI signal has no sound in it.

This is temporary, and so is the recording. To keep the circuit, see [Keep a program after power-off](../store/index.md).

## Now try this

1. Record "Anna" or "level" and play it backwards. Does the picture look the same from both sides?
2. **Twice as fast:** add 2 to `place` instead of 1. Careful with the end.
3. **An echo:** play the sample from now plus half of the one from 2000 places before. You need to read the memory twice for each sample. There is plenty of time.
4. **Record only when it is loud:** start when a sample is larger than a limit, instead of with BTN0.

## If something goes wrong

| What you see | Fix |
|---|---|
| The picture is a flat line | Check the pins of `mic_clk` and `mic_data` |
| The picture is a full block, always | `average` is missing, or `sample` is not `signed` |
| It is only noise, and quiet | Go closer to the board. Zoom also makes the noise larger if nothing is loud |
| Playing has the wrong speed | `clk` of the microphone must be the 25 MHz clock `dot` |

## Read more (official)

- RealDigital: [Audio recorder and player](https://www.realdigital.org/doc/cb8179eb3d887abc0a1cafccf15f9db5), the same project in another way
- RealDigital: [Pulse width and pulse density modulation](https://www.realdigital.org/doc/333049590c67cb553fc7f9880b2f79c3), the signal of the microphone

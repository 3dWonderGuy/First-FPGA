# V12: Your own photo

**You will make:** a photo on your monitor that lives inside the FPGA. Five switches are photo filters: negative, black and white, mirror, upside down and big squares.

**You will learn:** how a circuit can start with data already in its memory, how to work with a memory that answers late, and how filters work.

!!! note "Test status"
    The simulation compared more than 2 million dots with the photo file, for each filter alone and for all together, with 0 wrong. Timing is met. On a
    rev D board, the photo and all five switches work on a real monitor (2026-12-30).

**You need:** the board, Vivado and an HDMI monitor. Do [V10](10_recorder.md) (memory) and [V11](11_pong.md) (screen) first.

## The idea

In V11, the circuit worked out each colour. Nobody can write a formula for a photo of your cat, so this time the colours come from a **memory**.

But does it fit? The chip has 50 memory blocks, together 1.8 million bits:

| Picture | Bits | Fits? |
|---|---|---|
| 640 x 480 dots, 24 bits each | 7.4 million | No |
| 320 x 240 dots, 24 bits each | 1.8 million | Not quite |
| **320 x 240 dots, 12 bits each** | **0.9 million** | **Yes** |

So we make two compromises. Each dot of the photo becomes a square of 2 x 2 dots on the monitor. And red, green and blue have 16 steps each instead of 256.

## Part 1: Turn a picture into a text file

Make a project named `my_photo`. Get the files from
[examples/v12_photo](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v12_photo). `example.bmp` is an evening at a lake. It was drawn with formulas, so everybody may use it.

**To use your own photo:** open it in any picture program, cut it to the shape **4:3**, and export it as **BMP** with **24 bits**. The size does not matter.

Then type these two lines in Vivado's **Tcl Console**, one after the other, with your own paths:

```tcl
source /path/to/photo.tcl
photo_to_mem /path/to/picture.bmp /path/to/photo.mem
```

It answers `Done: 640 x 480 dots became 320 x 240`. Look into `photo.mem` with a text editor: each line has 12 characters. Three of them are one dot: red, green and blue, each from `0` to `f`.

**Why does the picture not have ugly stripes?** With only 16 steps, a sky would show bands. So the script mixes neighbouring dots: some a little brighter, some a little darker. From
far away, your eye sees the colour in between. This is called **dithering**. Newspapers print photos in a similar way. Go close to the monitor and you can see it.

## Part 2: A memory that is already full

```verilog
--8<-- "examples/v12_photo/photo_memory.v"
```

`$readmemh` reads the text file **while Vivado builds**. The photo then becomes a part of the bitstream. The board never sees the file.

Add `photo.mem` with **Add Sources**, as a **design source**. If your file window does not show it, set the type of files to **All Files**.

**Why four dots in one place?** The simple way is one dot in each place: 76,800 places. But one memory block is at most 32,768 places long, so Vivado must join blocks into longer ones. On this
chip, Vivado 2026.1 did this in a way that its own check then refused (`REQP-1962`). With four dots side by side, the memory has only 19,200 places, and no joining is needed.

To find a dot, you divide its number by 4. The result is the place, and the rest says which of the four. In binary, dividing by 4 means leaving out two bits. No
circuit is needed for that.

## Part 3: Find the dot and change it

```verilog
--8<-- "examples/v12_photo/photo.v"
```

### The memory answers one tick late

If you ask for dot 5, the answer comes when the screen already wants dot 6. So the whole picture would be shifted.

The solution is to **ask early**: `next_x` is the dot that comes next. You ask for it now, and the answer is there in time. This is easy, because we always know which dot comes
next.

### Two kinds of filters

| Kind | Filters | What it changes |
|---|---|---|
| **Where** do we look? | Mirror, upside down, squares | The address, **before** the memory |
| **What** do we see? | Black and white, negative | The colour, **after** the memory |

- **Mirror:** instead of column 0, take column 319. The photo in the memory stays the same.
- **Big squares:** set the three lowest bits to 0. Then columns 0 to 7 all show column 0.
- **Black and white:** the middle of red, green and blue. Green counts twice, because your eye sees green best.
- **Negative:** `~` turns every bit round. Bright becomes dark.

A computer program goes through all dots, one after another, and needs time for each filter. Here the filters are wires in the path of the picture. They cost no time at all, and you can
turn them on and off while you look.

## Part 4: Put it together

```verilog
--8<-- "examples/v12_photo/photo_top.v"
```

Add `screen.v`, `tmds_encode.v` and `tmds_send.v` from V11, `pins.xdc` (**constraints**) and `photo_test.v` (**simulation source**).

## Part 5: Simulate

```text
2150400 dots checked, 0 wrong
```

The test paints seven whole pictures, so it needs some seconds. Click **Run All** if it stops early. These are the pictures it saved:

![The photo and five filters](img/v12_filters.png)

From the left: no filter, negative, black and white. Below: mirror, upside down, big squares.

## Part 6: Build and load it

**Generate Bitstream**, and load it as in [V1](01_switches.md#part-5-build-it-and-load-it).

Look at **Reports**, **Utilization**: the photo uses **48 of 50** memory blocks, but only 3 percent of the lookup tables. **WNS** is 24.6 ns of 40.

If you change the photo later, make `photo.mem` again and build again. If you copied the file into the project, you must replace **that** copy.

## What you should see

Connect the monitor and choose its HDMI input. You see the lake, or your photo.

| Switch up | Filter |
|---|---|
| **SW0** | Negative |
| **SW1** | Black and white |
| **SW2** | Mirror |
| **SW3** | Upside down |
| **SW4** | Big squares |

You can use several at the same time.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. **Only the red part:** a new filter that sets green and blue to 0.
2. **Turn by 180 degrees.** You do not need new code. Which two switches do it?
3. **Bigger squares:** what must change for 16 instead of 8?
4. **Zoom:** show only the middle of the photo, with each dot 4 x 4 large.
5. **Pong on your photo:** use `photo` instead of the chess board in V11.

## If something goes wrong

| What you see | Fix |
|---|---|
| Everything is black | `photo.mem` was not found. Search the synthesis log for `readmem` |
| `REQP-1962` | The memory is longer than 32,768 places. Put several dots into one place |
| The picture is torn into slanted lines | The photo is not 320 dots wide in the file. Use `photo.tcl` |
| One wrong column at the edge | You ask too late. Use `next_x`, not `x` |
| `photo_to_mem` says the file has 8 bits | Export it as a 24-bit BMP |

## Read more (official)

- AMD: [How to write a memory so that Vivado understands it](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/RAM-HDL-Coding-Techniques), also with a start file
- RealDigital: [Letters from a block RAM](https://www.realdigital.org/doc/93562a1dd6587887f4265d6ecac23929), text on a screen in the same way
- RealDigital: [HDMI on the Blackboard](https://www.realdigital.org/doc/189f72e0ee822643d7946fb639754841)

**Next:** [V13: Record your voice](13_voice.md)

# Your building blocks

These blocks come from the [Verilog projects](../verilog/01_switches.md). Copy the file into your project and use it like a bought part. Each one has done its job on the board, unless marked otherwise.

| Block | Does | Clock | Also needs | From |
|---|---|---|---|---|
| [`button.v`](#button) | A clean button | 100 MHz | | [V5](../verilog/05_button.md) |
| [`display.v`](#display) | The four digits | 100 MHz | `digit_to_segments.v` | [V6](../verilog/06_display.md) |
| [`decimal_digit.v`](#decimal-digit) | Counts 0 to 9 | any | | [V6](../verilog/06_display.md) |
| [`digits.v`](#digits) | A number into decimal digits | none | | [VC1](../together/01_race.md) |
| [`dimmer.v`](#dimmer) | Brightness 0 to 255 | 100 MHz | | [V9](../verilog/09_fade.md) |
| [`memory.v`](#memory) | Remembers many bits | any | | [V10](../verilog/10_recorder.md) |
| [`screen.v`](#screen) | HDMI, 640 x 480 | 100 MHz | `tmds_encode.v`, `tmds_send.v` | [V11](../verilog/11_pong.md) |
| [`microphone.v`, `speaker.v`](#microphone-and-speaker) | Sound in and out | 25 MHz | | [V13](../verilog/13_voice.md), not tried by hand |

All files are in [examples](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples), in the folder of their project.

**Another clock?** The blocks count ticks. With the 25 MHz clock `dot`, divide their number by 4: `button #(.STEADY(250_000))`, `display #(.TURN(25_000))`, `dimmer #(.STEP(25))`.

## Button

`level` is 1 as long as it is held. `pressed` is 1 for a single tick at each press, so use it for counting. It works for switches too.

```verilog
--8<-- "examples/reference/all_blocks.v:button"
```

## Display

Four bits for each digit. The values 10 to 15 keep a digit dark.

```verilog
--8<-- "examples/reference/all_blocks.v:display"
```

## Decimal digit

Put several in a row: `carry` of one goes to `add` of the next.

```verilog
--8<-- "examples/reference/all_blocks.v:decimal_digit"
```

## Digits

If you already have a normal number, up to 65535.

```verilog
--8<-- "examples/reference/all_blocks.v:digits"
```

## Dimmer

For a colour light, use three. For the eye, square the level first: see [V9](../verilog/09_fade.md#why-the-square).

```verilog
--8<-- "examples/reference/all_blocks.v:dimmer"
```

## Memory

`out` comes one tick after `address`. For more than one bit in each place, change `reg data` to `reg [7:0] data`, and also `in` and `out`. Stay below 32,768 places, and make it wider instead: see [V12](../verilog/12_photo.md).

```verilog
--8<-- "examples/reference/all_blocks.v:memory"
```

## Screen

It gives you `x` and `y`, and you give it the colour in the same tick. **Use `dot` as the clock for everything that belongs to the picture.** Move things when `new_picture` is 1.

```verilog
--8<-- "examples/reference/all_blocks.v:screen"
```

## Microphone and speaker

9766 samples a second, from -32767 to 32767. `ready` is 1 for one tick with each new one. Both need a 25 MHz clock, for example `dot` from the screen.

```verilog
--8<-- "examples/reference/all_blocks.v:sound"
```

!!! warning "With headphones"
    This example plays the microphone directly. With loudspeakers next to the board it can whistle loudly. Do not put headphones on your ears before you know how loud it is.

## Blocks for C

[The starter circuit](../starter/README.md) connects most parts of the board to C. [VC1](../together/01_race.md) shows how to add your own Verilog block to it.

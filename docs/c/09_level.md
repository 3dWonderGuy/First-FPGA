# C9: Digital level

**You will make:** tilt the board and a light moves along the ten LEDs, like the
bubble in a level. The display shows the angle in degrees.

**You will learn:** talking to a chip over SPI, and why gravity tells you the angle.

!!! note "Test status"
    Built and run on a rev D board on 2026-12-29. The sensor answered, and the
    angle matched its raw numbers with the board lying still. The light moves when
    the board is tilted.

## Make it

You need the platform from [the starter circuit](../starter/README.md). Use the
same clicks as [C1](01_buttons/README.md), steps 1 to 7, but add the library
below **before** you click Build.

| Box | Value |
|---|---|
| Name | `my_level` |
| Platform | `starter_platform` |
| Source file | `~/fpga/c09_level/main.c` |

**Add the maths library**

1. In the Explorer, open your app, then **Settings > UserConfig.cmake**.
2. Click **Libraries** under Linker Settings.
3. Under the libraries list, click **Add Item**, type `m` and press Enter.

![The Libraries setting](img/libraries.png)

**Why?** `#include <math.h>` only promises that `atan2f` exists. The finished code
for it is in a separate file, the library `m`. Vitis leaves it out to keep programs
small. Without it you get `undefined reference to 'atan2f'`, which means:
"I know the name, but nobody gave me the code."

## What you should see

- Lay the board flat and press **BTN0**. The display shows `0` and LD5 is on.
- Tilt it: the light moves one LED for every 5 degrees.
- If it does not react to left and right, flip **SW0** to measure the other direction.

The display has no minus sign. The light shows which side is up.

## The code

```c
--8<-- "examples/c09_level/main.c"
```

## Why it works

- **Why gravity gives the angle.** The accelerometer feels the push that holds it
  up. Lying flat, all of it is on the z axis. Tilted, x or y gets a share, and the
  bigger the tilt, the bigger the share. `atan2f` turns the shares into an angle.
- **Why ask for an ID first.** It proves the wires, the clock and the settings are
  right before you trust any measurement. `0x68` is this chip's fixed answer.
- **Why send two bytes to read one.** SPI moves one bit out and one bit in on every
  tick. While you send the question, the answer cannot exist yet, so you send an
  empty byte to make room for it.
- **Why SPI here and I2C for temperature.** I2C needs only two wires but is slower.
  SPI uses more wires and is faster, which suits a sensor that measures all the time.
- **Why smooth it.** Every small shake counts as movement. Taking only 20% of each
  new value calms the light down. Less is calmer but slower to react.
- **Why a "flat" button.** Your table and the sensor are never perfectly level.

**A limit to know:** shaking also pushes the sensor, so the angle is only right
when the board is held still. Drones and phones add the gyroscope to fix this.

## Now try this

1. Make each LED mean 2 degrees instead of 5.
2. Change `0.2f` to `0.02f` and feel the difference.
3. Light all ten LEDs when the board is exactly flat.

## If something goes wrong

| What you see | Fix |
|---|---|
| `undefined reference to 'atan2f'` | Add the library `m`, see above |
| "The sensor did not answer" | The wrong circuit is loaded. Use the starter circuit |
| The light moves the wrong way | Write `-angle` in the line that sets `place` |

## Read more (official)

- [The motion sensor on the Blackboard](https://www.realdigital.org/doc/7f359f787e945b7fcacd96a02ecde123), with its register list
- [The SPI bus](https://www.realdigital.org/doc/6c55fef7bba4a22ff35dce46a3c359af), how it works
- [The SPI controller](https://www.realdigital.org/doc/d1083e371f94b28e8868a69f17251767), inside the processor

Next: [C10: Mix any colour](10_colour.md)

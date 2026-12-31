# C10: Mix any colour

**You will make:** turn the thumbwheel to choose a colour. LD10 shows it steadily,
and LD11 slowly breathes in the same colour. The display shows the colour's number.

**You will learn:** how switching a light on and off looks like brightness, and how
three colours make all the others.

!!! note "Test status"
    Built and run on a rev D board on 2026-12-29. The colour values sent to the
    lights were correct, and LD10 changes colour with the wheel.

## Make it

You need the platform from [the starter circuit](../starter/README.md). Then use
the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_colour` |
| Platform | `starter_platform` |
| Source file | `~/fpga/c10_colour/main.c` |

## What you should see

| Wheel | Display | Colour |
|---|---|---|
| One end | about 0 | Red |
| A third of the way | about 120 | Green |
| Two thirds | about 240 | Blue |
| Other end | about 359 | Red again |

## The code

```c
--8<-- "examples/c10_colour/main.c"
```

## Why it works

- **Why switch it on and off?** An FPGA pin is only on or off, never half on. So
  the circuit switches the light about 760 times a second. On for a quarter
  of the time looks like a dim light, because your eye is too slow to see the
  blinking. This is called **pulse width modulation**, or PWM.
- **Why is the switching done in the circuit?** It never stops and must be even. C
  only writes three numbers from 0 to 255 and is free to do other things. The
  Verilog is one comparison per colour: *is the counter still below the number?*
- **Why do three colours make all of them?** There are three tiny LEDs in one case.
  Your eye has three kinds of colour sensors, so red and green light together look yellow.
- **Why a circle of 360?** After blue comes purple, then red again, with no edge.
  This way of numbering colours is called **hue**. One wheel can then choose any
  colour, instead of needing three wheels.
- **Why `level * level`?** Your eye notices a small change in the dark, but not in
  bright light. With plain numbers, breathing seems to jump up and then stay
  bright. Squaring makes it look even.
- **Why only 80 of 255?** These LEDs are very bright up close.

Servos use pulses too, but there the *length* of the pulse means an angle.

## Now try this

1. Make LD11 show the opposite colour: `(hue + 180) % 360`.
2. Replace `level * level / 255` with `level` and compare the breathing.
3. Let the colour change by itself, without the wheel.

## If something goes wrong

| What you see | Fix |
|---|---|
| Nothing lights up | The old circuit is loaded. Use `starter_platform` |
| The display jumps by one or two | Normal: the voltage is never perfectly still |

## Read more (official)

- [Pulse width modulation](https://www.realdigital.org/doc/333049590c67cb553fc7f9880b2f79c3)
- [XADC](https://www.realdigital.org/doc/e9e203ee8948f149613078755d6ece41), which reads the wheel
- [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)

Next: [C11: Wi-Fi scanner](11_scanner.md)

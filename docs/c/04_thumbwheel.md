# C4: Thumbwheel

**You will make:** turn the thumbwheel and LD0 to LD9 light up as a bar.

**You will learn:** reading a voltage. This turns something smooth, like a knob, into a number.

!!! note "Test status"
    Run on a rev D board on 2026-12-29. The analog reader works: it measured the chip temperature correctly. The wheel read 1, which is almost zero, but **turning it has not been tested yet**.

## Make it

Follow the same clicks as [C1](01_buttons/README.md), steps 1 to 7, with these changes:

| Box | Value |
|---|---|
| Name | `my_wheel` |
| Platform | `platform` |
| Source file | `~/fpga/c04_thumbwheel/main.c` |

## What you should see

Turn the wheel slowly from one end to the other. The bar should grow from 0 to 10
LEDs, and the numbers should go from about 0 to about 4095.

## The code

```c
--8<-- "examples/c04_thumbwheel/main.c"
```

## How it works

- The wheel gives a voltage between 0 and 1 volt. The **XADC** inside the chip
  measures it as a number from 0 to 4095.
- **`>> 4`** removes four unused bits.
- **`(1u << count) - 1`** makes a bar: for 3 it gives binary `111`.
- It prints only when the value moves by more than 20, because the last digits
  always wobble a little.

## Now try this

1. Show one moving dot instead of a bar: `1u << (count - 1)`, and take care when `count` is 0.
2. Use the wheel to set the blink speed.
3. Print the voltage in millivolts: `value * 1000 / 4096`.

## If something goes wrong

| What you see | Fix |
|---|---|
| The bar never reaches 10 LEDs | Put the largest number you see in `WHEEL_MAX` |
| It stays at 0 | Turn the wheel all the way to the other end |

## Why it is done this way

- **Why a converter is needed.** The wheel gives a voltage, which can be anything
  in between. A processor only knows numbers, so the XADC measures the voltage and
  gives back a number.
- **Why ten LEDs lose detail.** The converter sees thousands of steps, and the bar
  can only show eleven.

## Read more (official)

- RealDigital: [XADC](https://www.realdigital.org/doc/e9e203ee8948f149613078755d6ece41)

Next: [C5: Timer](05_timer.md)

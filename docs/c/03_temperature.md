# C3: Temperature

**You will make:** the board sends its temperature to your computer once a second.

**You will learn:** I2C, a two-wire link that many sensors use, and printing decimals without `%f`.

!!! note "Test status"
    Run on a rev D board on 2026-12-29. It read a steady 34.0 to 34.3 C on a board that had been on for hours. It has not been compared with a real thermometer.

## Make it

Follow the same clicks as [C1](01_buttons/README.md), steps 1 to 7, with these changes:

| Box | Value |
|---|---|
| Name | `my_temperature` |
| Platform | `platform` |
| Source file | `~/fpga/c03_temperature/main.c` |

## What you should see

```text
Temperature sensor
34.250 C
34.250 C
34.125 C
```

This is the board's own temperature, so it is warmer than the room. Put a finger
on the sensor and it should change slowly.

## The code

```c
--8<-- "examples/c03_temperature/main.c"
```

## How it works

- Every I2C part has an **address**. This sensor's is `0x48`.
- The sensor sends **two bytes**. The top 11 bits are the temperature, in steps
  of 0.125 degrees.
- **`raw / 32`** removes the 5 unused bits. **`* 125`** gives thousandths of a degree.
- `xil_printf` cannot print decimals, so the code prints the part before the
  point and the part after it separately.
- We saw one wrong first reading (0.125 C) during testing, so the code throws
  the first one away.

## Now try this

1. Print Fahrenheit too: `milli * 9 / 5 + 32000`.
2. Remember the highest and lowest value and print them.
3. Turn LD8 red above a limit you choose. Copy the pin code from C1.

## If something goes wrong

| What you see | Fix |
|---|---|
| "No answer from the sensor" | Check that the address is `0x48` |
| "I2C init failed" | The platform was made without the rev D settings |

## Why it is done this way

- **Why it reads twice.** After a pause, the first reading can still have the old whole degrees and
  be wrong by one degree. [How we found out](15_logger.md#a-second-bug-wrong-by-one-degree)
- **Why an address.** I2C uses two wires for many chips. Every chip hears every
  message, so each message starts with a name. The sensor answers to `0x48`.
- **Why it reads warmer than the room.** The sensor sits on a circuit board next to
  chips that make heat.

## Read more (official)

- RealDigital: [LM75B temperature sensor](https://www.realdigital.org/doc/04f9112babd3766d9dbb9a786c96ec14)
- RealDigital: [I2C bus](https://www.realdigital.org/doc/6da47099f4ada78618d85b3d68613ac8)
- RealDigital: [I2C controller](https://www.realdigital.org/doc/1d42829ddc326b373960f69c7149f7b1)

Next: [C4: Thumbwheel](04_thumbwheel.md)

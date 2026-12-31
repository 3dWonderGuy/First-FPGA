# C2: Talk to the board

**You will make:** type a letter on your computer and the board reacts. `0` to `9` flip an LED, `r` `g` `b` set the colour of LD8, `o` turns everything off.

**You will learn:** receiving messages, making decisions with `if`, and flipping single bits.

!!! note "Test status"
    Run on a rev D board on 2026-12-29. All commands answered correctly, also when typed in the Vitis Serial Monitor. The lights themselves are still to be confirmed by eye.

## Make it

Follow the same clicks as [C1](01_buttons/README.md), steps 1 to 7, with these changes:

| Box | Value |
|---|---|
| Name | `my_keyboard` |
| Platform | `platform` |
| Source file | `~/fpga/c02_keyboard/main.c` |

## What you should see

Click inside the **/dev/ttyUSB1** tab and type. You do not press Enter.

![Typing in the Serial Monitor](img/serial_typing.png)

The monitor also shows the key you typed, so `3` gives `3LD3 on`.

## The code

```c
--8<-- "examples/c02_keyboard/main.c"
```

## How it works

- **`XUartPs_RecvByte`** waits until a key arrives. Nothing else happens while it waits.
- **`key - '0'`** turns the character `'3'` into the number 3. Characters are
  stored as numbers, and the digits are in order.
- **`lights ^= 1u << n`** flips one bit and leaves the others alone.
- **LD0 to LD9** go through the FPGA (`XGpio`). **LD8's colours** are on the
  processor (`XGpioPs`). That is why there are two kinds of code.

!!! warning "Two things called LD8"
    The board has a plain LED number 8 in the row LD0 to LD9 in our code, and
    RealDigital's code also calls the processor's colour LED "LD8". Key `8`
    flips the plain one, and `r` `g` `b` change the colour one. The name printed
    next to the colour LED on your board may be different.

## Now try this

1. Add `y` for yellow: red and green together.
2. Add `a` to turn all ten LEDs on. Hint: `0x3FF`.
3. Make `+` and `-` move one light left and right.

## If something goes wrong

| What you see | Fix |
|---|---|
| Nothing happens when you type | Click inside the serial tab first |
| Only some letters arrive | Another program is also reading the port. Close it |

## Why it is done this way

- **Why 115200.** There is no clock wire between the board and the computer, only
  data. Both sides must agree on the speed beforehand, or they read the bits at
  the wrong moments and you get nonsense letters.
- **Why UART 1.** The processor has two, and only this one is wired to the USB port.

## Read more (official)

- RealDigital: [UARTs and serial ports](https://www.realdigital.org/doc/7d93df01f5ae9bcb7a0e6859badee09c)
- RealDigital: [UART controller](https://www.realdigital.org/doc/ef3498f424aaa1b20b5199907ba12b4c)

Next: [C3: Temperature](03_temperature.md)

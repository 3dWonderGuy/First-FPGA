# C7: Remember a number

**You will make:** a number that is still there after the power goes off. BTN4 adds one, BTN5 saves. You can also type `+`, `-` and `s`.

**You will learn:** writing to the flash chip from your own program.

!!! note "Test status"
    Run on a rev D board on 2026-12-29. It saved a number, was restarted, and remembered it. The program stored in flash still started afterwards. **Turning the power off has not been tested yet**, nor have the buttons.

## Make it

Follow the same clicks as [C1](01_buttons/README.md), steps 1 to 7, with these changes:

| Box | Value |
|---|---|
| Name | `my_save` |
| Platform | `platform` |
| Source file | `~/fpga/c07_save/main.c` |

!!! warning "Do not change `SAVE_ADDRESS`"
    A lower number could erase the program that starts the board. Also, do not
    save again and again in a fast loop: flash wears out after many erases.

## What you should see

The first time:

```text
Nothing saved yet. Starting at 0
+ - change, s save (BTN4 adds, BTN5 saves)
1
2
Saved
```

Click Run again and it says `I remember: 2`.

To test it with the power off: save a number, turn the board off and on, then
click Run again.

## The code

```c
--8<-- "examples/c07_save/main.c"
```

## How it works

- The flash chip holds 16 MB. `BOOT.bin` uses about the first 2 MB. This program
  uses only the **last 256 KB**.
- Flash must be **erased** before it can be written, and it erases a whole block
  at once.
- **`MAGIC`** is a number we chose. If it is there, we know we saved something.
  Empty flash is not zero, so this check matters.
- After writing, the program reads the number back to be sure.

## Now try this

1. Count how often the program has started: add one and save at the beginning.
2. Save the best time from [C6](06_reaction.md).
3. Add a key that sets the number back to 0.

## If something goes wrong

| What you see | Fix |
|---|---|
| "Save FAILED" | Turn the board off and on, then try again |
| It forgot the number | Did it say "Saved"? Changing the number does not save it |
| The board no longer starts from flash | `SAVE_ADDRESS` was lowered and erased `BOOT.bin`. Store it again with [Program Flash](../store/index.md) |

That is the last project that needs no new circuit. Next comes one shared circuit for the switches, number display, servos and motion sensor.

## Why it is done this way

- **Why erase first.** Flash can turn a 1 into a 0 for one bit, but back to 1 only
  for a whole block at once.
- **Why not save all the time.** Each erase wears the flash a little, so save only
  when something changed.

## Read more (official)

- RealDigital: [The SPI bus](https://www.realdigital.org/doc/6c55fef7bba4a22ff35dce46a3c359af)

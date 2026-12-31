# C8: Switches and the number display

**You will make:** each switch lights an LED, and the display counts how often you press a button.

**You will learn:** reading many inputs at once, and telling "is down" from "was just pressed".

!!! note "Test status"
    Built and run on a rev D board on 2026-12-29. The program read the switches,
    and three presses of BTN0 showed `0003`. BTN1 and BTN2 are not tried yet.

## Make it

You need the platform from [the starter circuit](../starter/README.md). Then use
the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_switches` |
| Platform | `starter_platform` |
| Source file | `~/fpga/c08_switches/main.c` |

## What you should see

- SW0 to SW9 turn LD0 to LD9 on and off. SW10 and SW11 have no LED.
- The display shows `0000`. **BTN0** adds one, **BTN1** takes one away, **BTN2** goes back to zero.

## The code

```c
--8<-- "examples/c08_switches/main.c"
```

## Why it works

- **Why one read gives twelve switches.** The wires sit side by side in one
  number, one bit each. The processor reads them all at the same moment.
- **Why `buttons & ~old_buttons`.** The loop runs 50 times a second. Without
  this, one press would count many times. It keeps only buttons that are down
  now and were up last time.
- **Why wait 20 ms.** Metal contacts bounce for a few milliseconds when they
  touch. Looking less often skips the bounces.
- **Why `to_digits`.** The circuit shows hexadecimal, where 42 would appear as
  `002A`. Giving each decimal digit its own four bits shows `0042`.
- **Why there is no display timing in the C code.** The circuit does it. If your
  program is busy or stops, the number stays on.

## Now try this

1. Show the switches as a number on the display.
2. Hide the zeros in front. Hint: bits 20 to 23 turn digits off.
3. Make BTN3 add ten.

## If something goes wrong

| What you see | Fix |
|---|---|
| `XPAR_GPIO_LED_BASEADDR` undeclared | The app uses the old platform. Choose `starter_platform` |
| LEDs work, display stays dark | The old circuit is loaded. Check the bitstream in the launch settings |

## Read more (official)

- [Seven-segment display](https://www.realdigital.org/doc/ad0c5fbdaddde0e930abbd9eda84f88b)
- [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)

Next: [C9: Digital level](09_level.md)

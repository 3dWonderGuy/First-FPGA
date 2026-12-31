# V6: Numbers on the display

**You will make:** a counter from 0 to 9999 on the four-digit display. BTN0 counts, BTN1 goes back to 0, and SW0 lets it run by itself.

**You will learn:** how to write a table in Verilog, how four digits share the same wires, and how a circuit counts in tens.

!!! note "Test status"
    The simulation read more than 10,000 numbers from the display, with 0 wrong. Timing is met. On a rev D board, it counts
    correctly with BTN0 and with SW0 (2026-12-30).

**You need:** only the board and Vivado. Do [V5](05_button.md) first: its button block is used here again.

## The idea

Each digit is made of seven bars with the names A to G:

```text
     AAA
    F   B
    F   B
     GGG
    E   C
    E   C
     DDD
```

A 1 is bars B and C. An 8 is all of them.

Four digits with 8 lights each (seven bars and a point) would need 32 wires. This display has only **12**: 8 for the bars and points, shared by **all** digits, and 4 that
say which digit is on. So only one number can be shown at a time.

The trick: show digit 0 for a thousandth of a second, then digit 1, then 2, then 3, and start again. Each digit lights up 250 times a second. Your eye
is too slow to see it, just like LD4 in [V4](04_blink.md). This is called **multiplexing**, and most big displays work like this.

!!! warning "Here, 0 means on"
    On this display, a bar is on when its wire is **0**, and a digit is on when its wire is **0**. This is common for displays. It is called
    **active low**. Remember it when everything looks the wrong way round.

## Part 1: The table

Make a project named `my_display`, and create `digit_to_segments`:

```verilog
--8<-- "examples/v6_display/digit_to_segments.v"
```

- `case` is a table: look for the matching line and take the value.
- `always @(*)` means: whenever an input changes. There is **no clock**, so this is plain logic as in [V2](02_gates.md), and Vivado makes lookup
  tables from it.
- **Always write `default`.** If a case is missing, the circuit has to remember the old value. Vivado then builds a memory you did not want,
  called a **latch**.
- `4'd2` is a 4-bit number written in decimal, `7'b0100100` is a 7-bit number written in binary.

## Part 2: Taking turns

Create `display`:

```verilog
--8<-- "examples/v6_display/display.v"
```

1. `count` and `turn` are the clock divider from V4: every millisecond, the next digit has its turn. `turn` has two bits, so after 3 comes 0
   by itself.
2. The first `case` picks four of the 16 bits. This is a **multiplexer**: many inputs, one output, and a number that chooses.
3. The table changes these four bits into bars.
4. At the start of each turn, everything is dark for a very short time. The parts that switch the digits need a moment to turn off. Without the pause, you
   can see a weak copy of one digit on the next.

You can use this block in all later projects. Give it 16 bits, and connect the pins.

## Part 3: Counting in tens

A binary counter with four bits goes to 15, but a digit must stop at 9. Create `decimal_digit`:

```verilog
--8<-- "examples/v6_display/decimal_digit.v"
```

At 9 it does what you do on paper: write 0, and carry 1 to the next digit. So four of these in a row count to 9999. It is the same idea as the
[adder](03_adder.md).

## Part 4: Put it together

Add `button.v` from V5, and create `number_counter`:

```verilog
--8<-- "examples/v6_display/number_counter.v"
```

- `add` is 1 for one tick when you press, **or** when SW0 is up and a tenth of a second has passed.
- The switch goes through a button block too. A switch bounces just like a button.
- `dp = 1` keeps the points dark. Connect everything on the display, even what you do not use. A pin that nobody drives can light up weakly.

Add `pins.xdc` (**constraints**) and `display_test.v` (**simulation source**) from
[examples/v6_display](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v6_display). `number_counter` must be the top module.

## Part 5: Simulate

This test has an "eye". It does not look inside the circuit. It looks only at the wires to the display, remembers which bars were on at each digit, and
reads the number from that. If two digits are on together, that is also a mistake.

```text
Read more than 10000 numbers, 0 wrong
```

![1233 is sent as 3, 3, 2, 1](img/v6_waves.png)

Follow the picture from `turn` = 0: `now` is 3, then 3, 2 and 1. That is 1233, from right to left. In `an`, the 0 moves from digit to
digit. At the end, `digits` changes to 1234.

## Part 6: See it, build it, load it

![Ones, tens, hundreds, thousands, display](img/v6_drawing.png)

Four digit counters in a row. The `carry` of each one goes to `add` of the next. All four values go to the display block.

Then **Generate Bitstream**, look at **WNS** (here 4.3 ns), and load it as in [V1](01_switches.md#part-5-build-it-and-load-it).

## What you should see

1. Press **BTN1**. The display shows **0000**.
2. Press **BTN0**. It goes up by one each time.
3. Push up **SW0**. It counts by itself, ten per second. Watch what happens at 0009, 0099 and 0999.
4. Pull SW0 down. It stops, and keeps the number.

From 0 to 9999 takes about 17 minutes. Then it starts again at 0000.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. **Make a stopwatch:** ten per second is already a tenth of a second for each count. Light the point that
   separates the seconds from the tenths. Which digit counts whole seconds? Hint: `dp` must be 0 only during the turn of that digit.
2. **See the turns:** in `number_counter`, set `TURN` to `10_000_000`. In `display.v`, `count` then needs 24 bits. Now you can watch the digits take
   turns. Make it shorter until your eye sees all four at once.
3. **Hide the zeros in front:** show `7` and not `0007`. Hint: the table shows nothing for 10 to 15, so send 15 for a zero with only zeros to its left.
4. **Show the adder from V3** on the display. How do you get from 27 to a 2 and a 7?

## If something goes wrong

| What you see | Fix |
|---|---|
| The bars that should be dark are on | 0 and 1 are the wrong way round. Here 0 is on |
| Each digit shows all four numbers on top of each other | `an` is not changing, or more than one digit is on |
| The digits flicker | `TURN` is too long |
| The number is in the wrong order | The right digit is `digits[3:0]` and `an[0]` |
| Vivado warns about an **inferred latch** | A `case` or an `if` without `default` or `else` in `always @(*)` |

## Read more (official)

- RealDigital: [Seven-segment display](https://www.realdigital.org/doc/ad0c5fbdaddde0e930abbd9eda84f88b), for this board
- RealDigital: [Seven-segment controller](https://www.realdigital.org/doc/586fb4c3326dcd493a5774b2a6050f41), how fast the turns should be
- RealDigital: [Light up the display with Verilog](https://www.realdigital.org/doc/1aff09723cd82bbf4b8fd48f4e0b0ad6)

**Next:** [V7: The combination lock](07_lock.md)

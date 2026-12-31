# A2: Decide and repeat

**You will make:** the number display counts how often you press BTN0. BTN1 sets it back to zero.

**You will learn:** how a program makes decisions, how a loop works, and how to stop a program exactly where something interesting happens.

!!! note "Test status"
    On a rev D board, 195 checks with the debugger had 0 wrong: 190 presses at different counts, among them 0009, 0999 and 9999, and also a held button, BTN1, and
    both buttons together (2026-12-30). It also counts real presses correctly.

**You need:** the board on USB with **JP2 on JTAG**, and **Vitis** with your workspace from [the setup page](00_setup.md). Do [A1](01_add.md) first.

## The idea

A processor goes from one line to the next. The only way to do something else is a **branch**: a jump to a label. And a decision is a branch that happens **only sometimes**.

It always takes two steps:

1. An instruction **compares** something. The answer goes into four single bits, the **flags**. The most important one is **Z**: "the result was zero".
2. A branch looks at the flags, and jumps or does not.

| Compare | It sets Z when |
|---|---|
| `cmp r0, r1` | r0 and r1 are the same (it calculates r0 - r1 and throws the result away) |
| `tst r1, #0b01` | none of these bits is 1 |
| `subs r0, r0, #1` | the new r0 is zero. The **s** at the end means: set the flags too |

| Branch | It jumps when |
|---|---|
| `beq` | **eq**ual: Z is 1 |
| `bne` | **n**ot **e**qual: Z is 0 |
| `b` | Always |

There is no `if` and no `while` in a processor. The C compiler makes both of them out of these two steps.

## The code

```armasm
--8<-- "examples/a02_count/main.S"
```

### An `if` is written the wrong way round

```c
if (button1) count = 0;          // C
```

```armasm
        tst     r1, #0b10        @ is it BTN1?
        beq     no_reset         @ no: skip the next line
        mov     r6, #0
no_reset:
```

You do not say when to **do** it, but when to **skip** it. That feels strange at first, and it is the most common mistake in assembly.

### Just pressed, or still down?

`bic r1, r0, r7` means: take r0, and clear every bit that is 1 in r7. So a button that was down last time already is removed. Only new presses are left. It is `buttons & ~old_buttons` from
[C8](../c/08_switches.md), in a single instruction.

### Counting like a human

The display shows four bits as one digit, so after 9 comes `A`. We want `10`. You could divide by ten, but this processor has **no instruction for dividing**! There is a nicer way:

```text
0009 + 1    = 000A       A is not allowed
000A + 0006 = 0010       done
```

There are 16 values in four bits, and we use only 10. Adding 6 jumps over the six that we do not want. After 0099, it has to happen twice, so there is a loop that goes one digit to the left each time.

### Waiting

```armasm
wait:
        subs    r0, r0, #1
        bne     wait
```

This is the smallest loop there is: count down to zero. I measured it on the board: 5,000,000 rounds took 5,000,028 ticks. So **one round takes one tick, although it has two instructions**. This processor often starts two
instructions at the same time. One tick is 1.5 billionths of a second (667 MHz), so our wait takes 15 milliseconds.

**Why wait at all?** A button bounces for a few milliseconds. Whoever looks only every 15 milliseconds sees one press and not five. It is the same idea as in [V5](../verilog/05_button.md).

## Part 1: Make the project

The same clicks as in [A1](01_add.md#part-1-make-the-project):

In Vitis, do [Part 2 of the setup page](00_setup.md#part-2-for-each-new-program) with these values:

| Box | Value |
|---|---|
| Name | `my_count` |
| Platform | `starter_platform` |
| Source file | `~/fpga/a02_count/main.S` |

Click **Build**, then **Run**, and press BTN0 a few times.

## Part 2: Stop where it gets interesting

You cannot step through the waiting loop: that would be 20 million clicks. So put up a stop sign, a **breakpoint**.

1. Stop the program, and click **Debug** instead of **Run**.
2. In **Disassembly**, click just **left** of the address of `add r6, r6, #1`. A red dot appears. The picture shows one at `bic`.

    ![A red dot is a breakpoint](img/a2_breakpoint.png)

3. Click **Continue**. The program runs, and nothing seems to happen.
4. Press **BTN0**. The program stops at once, exactly before it adds one.
5. Click **Step Over** a few times, and watch `r6` and the jumps.
6. Click the red dot again to remove it.

**See a carry:** when the program has stopped, double-click the value of `r6` and type `99`. Go on step by step until `done`. `r6` becomes `9A`, then `A0`, then `100`:

![r6 is 100. In r1, r2 and r3 you see that the loop went on to the third digit](img/a2_carry.png)

`r1` is `a00`, so the program looked at three digits. The third one was not `A`, and the loop ended.

## What you should see

- **BTN0** adds one. Holding it down counts only once.
- **BTN1** sets the display to `0000`.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. Let **BTN2** count down. Hint: `0010 - 1 = 000F`. Which number must you subtract then?
2. Let the switches choose how much one press adds.
3. **Without a jump:** replace the three lines for BTN1 with `tst r1, #0b10` and `movne r6, #0`. Almost every ARM instruction can have a condition like this.
4. Make the wait 100 times longer. What happens to quick presses?

## If something goes wrong

| What you see | Fix |
|---|---|
| It does the opposite | `beq` and `bne` are exchanged. Remember: you say when to **skip** |
| One press counts several times | The wait is too short, or `mov r7, r0` is missing |
| It never leaves the loop | `sub` does not set the flags, `subs` does |
| The display shows letters | The carry loop does not run |

## Read more (official)

- RealDigital: [ARM assembly instructions for a first project](https://www.realdigital.org/doc/ad2f32256366a7f6a39dde0113e5e665)
- RealDigital: [The processor from a programmer's view, part 1](https://www.realdigital.org/downloads/b7aecdea54a09e49bc7a605ff910a004.pdf) and [part 2](https://www.realdigital.org/downloads/550e609b0c1b3ea2b1307b055c5ababa.pdf) (PDF)
- RealDigital: [Seven-segment display](https://www.realdigital.org/doc/ad0c5fbdaddde0e930abbd9eda84f88b)

**Next:** [A3: Functions and the stack](03_functions.md)

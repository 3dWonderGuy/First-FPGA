# V7: The combination lock

**You will make:** a lock that opens only when you press the four buttons in the right order.

**You will learn:** the **state machine**. It is how a circuit does things in order, and you find one in almost every real design.

!!! note "Test status"
    The simulation tried all 256 possible codes: exactly one opened the lock. Timing is met. On a rev D board, it opens with
    the right code and turns red with a wrong one (2026-12-30).

**You need:** only the board and Vivado. Do [V5](05_button.md) and [V6](06_display.md) first: their blocks are used here again.

## The idea

A lock must know **where you are**. BTN3 is right as the second press, but wrong as the first. So the same button means different things at different times.

But a circuit has no steps. Everything is there at once. How can it know "we are at the second press"?

**It remembers it.** A few flip-flops hold a number, and that number says where we are. This is called the **state**. Then you only need rules: "if we are here, and
this happens, go there".

Always draw it first, before you write any Verilog:

```mermaid
stateDiagram-v2
    direction LR
    [*] --> LOCKED
    LOCKED --> ONE: BTN1
    ONE --> TWO: BTN3
    TWO --> THREE: BTN0
    THREE --> OPEN: BTN2
    OPEN --> LOCKED: any button
```

There is one more state, `WRONG`. From LOCKED, ONE, TWO and THREE, every other button goes there. After one second it goes back to LOCKED by itself.

Each box is a state. Each arrow is a rule. When the drawing is right, the Verilog is almost only copying.

## Part 1: The lock

Make a project named `my_lock`, and create `lock`:

```verilog
--8<-- "examples/v7_lock/lock.v"
```

Almost every state machine has these three parts:

| Part | The question | Here |
|---|---|---|
| **State** | Where are we? | `reg [2:0] state` |
| **Rules** | Where do we go next? | The `case` with one line for each state |
| **Outputs** | What do we show here? | The `assign` lines at the end |

- `localparam` gives a number a name. `OPEN` is easier to read than `4`.
- `if (any) state <= (keys == KEY1) ? ONE : WRONG;` reads as: if a button was pressed, go to ONE if it is the right one, otherwise to WRONG. If nothing was
  pressed, `state` is not changed, so we **stay**.
- Three bits can hold 8 states, and we use 6. `default` brings the lock back if it is ever in one of the other two.

### How does it wait for one second?

It is a state like the others. In `WRONG`, the timer counts, and when it is finished, the rule goes back to `LOCKED`. In all other states, the timer is held at 0, so it is
ready for the next time. While we wait, the buttons do nothing, because `WRONG` has no rule for them.

## Part 2: Put it together

Add `button.v` from V5, and `display.v`, `digit_to_segments.v` and `decimal_digit.v` from V6. **You change nothing in them.** Then create `lock_top`:

```verilog
--8<-- "examples/v7_lock/lock_top.v"
```

- The lock itself knows nothing about bouncing, displays or colours. It gets clean presses and says `open` or `wrong`. Keep the thinking part apart from
  the parts that touch the outside world: then it is easy to test, and easy to use again.
- `new_mistake` is the edge detector from V5. `wrong` is on for a whole second, but it must count only once.
- `dim` makes the colour light weaker, with the same trick as LD4 in [V4](04_blink.md).

Add `pins.xdc` (**constraints**) and `lock_test.v` (**simulation source**) from
[examples/v7_lock](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/v7_lock). `lock_top` must be the top module.

## Part 3: Simulate a thief

Four buttons and four presses give 4 x 4 x 4 x 4 = 256 codes. The test tries all of them:

```text
It opened with BTN1 BTN3 BTN0 BTN2
Tried 256 codes, 1 opened it
0 wrong
```

It is important to test both sides. A lock that opens with the right code is easy. **It must also stay closed for the 255 others.**

![The state goes 1, 2, 3, 4, 0](img/v7_waves.png)

Add `state` to the waves in every project with a state machine: click **my_lock** in **Scope** and drag `state` from **Objects**. Here it goes 1, 2, 3, 4 (open) and back
to 0. If something goes wrong in your own design, look here first.

## Part 4: Build and load it

**Generate Bitstream**, look at **WNS** (here 5.2 ns), and load it as in [V1](01_switches.md#part-5-build-it-and-load-it).

Vivado understands that this is a state machine. Click the **Log** tab and search for `inferred FSM` (**F**inite **S**tate **M**achine):

```text
  State |   New Encoding |   Previous Encoding
 LOCKED |            000 |                 000
    ONE |            101 |                 001
    TWO |            100 |                 010
  THREE |            011 |                 011
   OPEN |            010 |                 100
  WRONG |            001 |                 101
```

It gave your states **other numbers**, because these suit the chip better. That is fine, as you only use the names. It is one more reason to give them names.

## What you should see

| You do | Lights |
|---|---|
| Press **BTN1, BTN3, BTN0, BTN2** | LD0, LD1, LD2 and LD3 turn on one by one. Then LD10 is **green**: open |
| Press any button | Everything goes off: locked again |
| Press a wrong button | LD10 is **red** for one second, and the display counts one more wrong try |

Opening the lock sets the number back to 0. After 9 it starts again at 0.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## How safe is it?

Not very! It tells you **at once** when a button is wrong. So a thief finds the first button after at most four tries, then the second, and so on. That is at most 16 tries and not
256.

A good lock lets you enter all four and only then says yes or no. That is the best exercise on this page.

## Now try this

1. Change the code. Change the test too: what does it say if you forget?
2. **Make it safer:** always wait for four presses, then answer. Hint: add a `reg bad` that remembers if any press was wrong. Draw it first.
3. After three wrong tries, stay red for 10 seconds. Hint: `timer` needs more bits.
4. Close by itself after 5 seconds. You already have a state that does this.

## If something goes wrong

| What you see | Fix |
|---|---|
| One press goes through several states | You used `level` instead of `pressed`: the state changes at every tick |
| It never leaves a state | Look at `state` in the waves. Is there a rule for this state? |
| It is always red | Is BTN1 first? Did two buttons come together? That counts as wrong |
| It never stops being red | `PAUSE` is larger than `timer` can count |

## Read more (official)

- RealDigital: [The design of state machines](https://www.realdigital.org/doc/fc26cf6e35d2a61c6e2871dd9be9e21a), with a lock-like example with three buttons
- RealDigital: [A state machine in Verilog, step by step](https://www.realdigital.org/doc/46c3bd4a3605a4e09e6f7a3ba57c1e28)
- RealDigital: [Project 11: A digital stopwatch](https://www.realdigital.org/doc/bead67a33e35670e2b362c37f109b5e7)

**Next:** [V8: The reaction game](08_reaction.md)

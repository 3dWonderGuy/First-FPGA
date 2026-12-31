# Assembly cheat sheet

For the ARM processor on the board (Cortex-A9, 32 bits). The results were checked on the real processor.

## A program

```armasm
        .syntax unified
        .arm
        .equ    LEDS, 0x41200000     @ a name for a number
        .text
        .global main
main:
        ldr     r4, =LEDS
        mov     r0, #0b101
        str     r0, [r4]             @ LD0 and LD2 on
forever:
        b       forever
```

You write assembly in **Vitis**: see [the setup page](../assembly/00_setup.md). End the file with `.S`.

## Registers

| Register | Use | After a `bl` |
|---|---|---|
| `r0` to `r3` | Numbers for a function. The answer is in `r0` | May have changed |
| `r4` to `r11` | Yours | Still the same |
| `r12` | For a short time | May have changed |
| `sp` | The top of the stack | Still the same |
| `lr` | The way back | Has changed |
| `pc` | The next instruction | |

## Bring and put back

| Code | In C |
|---|---|
| `mov r0, #5` | `r0 = 5` |
| `ldr r0, =123456` | `r0 = 123456`, for large numbers |
| `ldr r0, [r1]` | `r0 = *r1` |
| `str r0, [r1]` | `*r1 = r0` |
| `ldr r0, [r1, #8]` | `r0 = r1[2]`, because each number has 4 bytes |
| `ldr r0, [r1], #4` | `r0 = *r1++` |
| `ldrb`, `strb` | The same with a single byte |

## Calculate

With `r1 = 12` and `r2 = 10`:

| Code | r0 | Meaning |
|---|---|---|
| `add r0, r1, r2` | 22 | r1 + r2 |
| `sub r0, r1, r2` | 2 | r1 - r2 |
| `mul r0, r1, r2` | 120 | r1 x r2 |
| `and r0, r1, r2` | 8 | Bits that are 1 in both |
| `orr r0, r1, r2` | 14 | Bits that are 1 in one of them |
| `eor r0, r1, r2` | 6 | Bits that are different |
| `bic r0, r1, r2` | 4 | r1 without the bits of r2 |
| `lsl r0, r1, #2` | 48 | Move left: times 4 |
| `lsr r0, r1, #2` | 3 | Move right: divided by 4 |
| `add r0, r1, r2, lsl #1` | 32 | r1 + r2 x 2, in one instruction |

There is **no** instruction for dividing. See [A4](../assembly/04_compiler.md#how-can-multiplying-divide) for the trick.

## Decide

First compare, then jump:

| Compare | Sets the flags from |
|---|---|
| `cmp r0, r1` | r0 - r1 |
| `tst r0, #0b100` | r0 AND 4: is bit 2 set? |
| `subs`, `adds`, `movs` | Their own result |

| Jump | When |
|---|---|
| `b` | Always |
| `beq` / `bne` | Equal / not equal |
| `blo` / `bhs` | Lower / higher or same, for numbers without a sign |
| `blt` / `bge` | Less / greater or equal, for numbers with a sign |
| `bhi` / `bls` | Higher / lower or same, without a sign |

## Patterns

```armasm
        cmp     r0, #10              @ if (r0 == 10) r1 = 0;
        bne     skip                 @ say when to SKIP
        mov     r1, #0
skip:

        mov     r0, #100             @ do 100 times
again:
        subs    r0, r0, #1
        bne     again

my_function:                         @ a function that calls others
        push    {r4, lr}             @ an even number of registers
        bl      another_one
        pop     {r4, pc}             @ give back, and return
```

A function that calls nobody and uses only r0 to r3 needs no `push`. It ends with `bx lr`.

## Read more (official)

- RealDigital: [ARM assembly instructions for a first project](https://www.realdigital.org/doc/ad2f32256366a7f6a39dde0113e5e665)
- RealDigital: [The processor from a programmer's view, part 1](https://www.realdigital.org/downloads/b7aecdea54a09e49bc7a605ff910a004.pdf) and [part 2](https://www.realdigital.org/downloads/550e609b0c1b3ea2b1307b055c5ababa.pdf) (PDF)

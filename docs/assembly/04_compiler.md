# A4: A race against the compiler

**You will make:** a race on your board. Four versions of the same function turn a number into decimal digits, and the display shows how many ticks each one needs.

**You will learn:** how to read what the C compiler writes, why it is so good at it, and when assembly is worth the work.

!!! note "Test status"
    On a rev D board, all four versions gave the right digits for all numbers from 0 to 9999, and the display and the LEDs followed the chosen version
    (2026-12-30). The four buttons work too.

**You need:** the board on USB with **JP2 on JTAG**, and **Vitis** with your workspace from [the setup page](00_setup.md). Do [A3](03_functions.md) first.

## The idea

Many people say: "Assembly is faster than C." Is that true? We can measure it. The processor has a counter that goes up with every tick, 667 million times a second. We read it before and after, and
subtract.

| Button | Version |
|---|---|
| **BTN0** | The assembly from A3: count how often 10 fits |
| **BTN1** | C, translated word by word |
| **BTN2** | The same C, **optimized** by the compiler |
| **BTN3** | A second assembly version, with a trick |

Make a guess before you go on!

## The code

The two assembly versions, in `digits.S`:

```armasm
--8<-- "examples/a04_race/digits.S"
```

And `main.c`, with the C versions and the race:

```c
--8<-- "examples/a04_race/main.c"
```

- **C and assembly in one program.** C only needs one line, `u32 digits_simple(u32 n);`. Because both follow the rules from A3, it can call the function like any other.
- **Why run it 20 times?** The first run is slower, because the program must first come from the big, slow memory into the small, fast one (the **cache**). We want to compare the functions and not the memory.
- **Why subtract `nothing`?** Calling and measuring also take time. So we measure an empty function too, and take that away.

## Part 1: Make the project

In Vitis, do [Part 2 of the setup page](00_setup.md#part-2-for-each-new-program). This time, choose two source files:

| Box | Value |
|---|---|
| Name | `my_race` |
| Platform | `starter_platform` |
| Source files | `main.c` and `digits.S`, both from `~/fpga/a04_race` |

Click **Build**, then **Run**.

## The result

At the start, your computer gets this message. These are the numbers from the board used for this guide:

| Version | Ticks for 4095 |
|---|---|
| Simple assembly | **1261** |
| C, not optimized | 127 |
| **C, optimized** | **46** |
| Clever assembly | 53 |

**The compiler won.** I wrote the "clever" version by hand, and it is still 7 ticks slower. The simple one is 27 times slower.

So the honest answer is: assembly is not faster just because it is assembly. **A good idea matters more than the language**, and the compiler knows many good ideas.

## Part 2: Read what the compiler wrote

1. Stop the program and click **Debug**. Now you see C, because the program begins in C.
2. Click left of the number of the line `out |= (n % 10) << shift;` in **`digits_c_fast`**, and then **Continue**. It stops there:

    ![The program stops in the C code](img/a4_c.png)

3. Click the tab **Disassembly**. If you do not see it, right-click into the code and look for it in the menu.

    ![The same place, as instructions](img/a4_asm.png)

You can read this now! It is one loop, from `umull` to `bhi`:

| Instruction | What it does |
|---|---|
| `umull r1, r3, lr, r2` | Multiplies by a strange number, and keeps the upper half of the result in r3 |
| `lsr r3, r3, #3` | Divides by 8. Now r3 is n / 10 |
| `add` and `sub` | n minus ten times r3: the last digit |
| `orr r0, r0, r1, lsl r12` | Puts the digit into its place |
| `bhi` | Again, if n was higher than 9 |

### How can multiplying divide?

This processor has no instruction for dividing. But dividing by 10 is the same as multiplying by 0.1, or by 0.8 and then dividing by 8.

There are no decimal points here, so the compiler takes a very large number instead: `0xCCCCCCCD` is 0.8 times 2<sup>32</sup>. The upper half of the product is then `n * 0.8`. One
multiplication replaces up to 409 rounds of my simple loop.

### Why is it faster than my clever version?

Look at `cmp r2, #9`. The compiler asks "is there another digit?" already at the **beginning**, while the multiplication is still running. My version asks at the end, when the result is there, and so it has to wait.
It also saves fewer registers. Such small things are hard for people and easy for a compiler.

### Without optimizing

Now look at **`digits_c_plain`** in the same window. It is the same C, but it has more than twice as many instructions. Many of them are `str` and `ldr`: after each step, it puts every variable into memory and brings it
back. That is slow, but good for finding mistakes, because each C line stays separate. That is why Vitis does **not** optimize a new project.

!!! tip "Make your own C programs faster"
    Open `UserConfig.cmake` in your app (**Settings**, in the list on the left) and change the optimization level from **-O0** to **-O2**. Then build again. If the debugger jumps around strangely afterwards, this is the
    reason.

## When is assembly worth it?

| Use | Take |
|---|---|
| Almost everything | C |
| Something the C language does not know, like the tick counter | One line of assembly inside C |
| The very first instructions after power-on | Assembly |
| **Understanding a program that behaves strangely** | **Reading** assembly |
| It must be much faster | A better idea. Or a circuit in [Verilog](../verilog/03_adder.md), which does many things at the same time |

The fourth line is the most useful one: you will read much more assembly than you write.

## What you should see

1. Put up all twelve switches: the number is 4095.
2. Press **BTN0** to **BTN3**, one after the other. **LD0** to **LD3** show who is running, and the display shows the ticks.
3. With BTN0, change the switches. A larger number needs more ticks. With BTN2, only the number of **digits** matters.

A few ticks more or less than in the table are normal.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. **Beat 46 ticks!** Move the question to the beginning, as the compiler does, and save fewer registers.
2. Try `optimize("O3")` and `optimize("Os")`. The second one makes the program small instead of fast.
3. Let the function add two numbers instead. How few instructions does the compiler need?
4. Write a C function that divides by 7, and look at its instructions. Which strange number does it use?

## If something goes wrong

| What you see | Fix |
|---|---|
| `undefined reference to digits_simple` | `digits.S` is not in the project, or `.global` is missing |
| All times are 0 | The tick counter was not started: the two lines at the beginning of `main` |
| Both C versions are equally fast | `noinline` or `optimize` is missing |

## Read more (official)

- RealDigital: [ARM assembly instructions for a first project](https://www.realdigital.org/doc/ad2f32256366a7f6a39dde0113e5e665)
- RealDigital: [The processor from a programmer's view, part 1](https://www.realdigital.org/downloads/b7aecdea54a09e49bc7a605ff910a004.pdf) and [part 2](https://www.realdigital.org/downloads/550e609b0c1b3ea2b1307b055c5ababa.pdf) (PDF)

**Next:** [VC1: The FPGA joins the race](../together/01_race.md)

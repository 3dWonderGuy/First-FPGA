# VC1: The FPGA joins the race

**You will make:** a small factory inside the FPGA with 16 workers, and a race between it and the processor. The display shows the time.

**You will learn:** when the FPGA is faster, when it is **not**, and how a C program gives orders to your own Verilog circuit.

!!! note "Test status"
    The simulation checked the digits of all 65,536 numbers, with 0 wrong. On a rev D board, the processor, one worker and 16 workers all found the same sum, 1349274
    (2026-12-30). The three buttons work too.

**You need:** the board on USB with **JP2 on JTAG**, Vivado and Vitis. Do [the starter circuit](../starter/README.md), [V9](../verilog/09_fade.md) and [A4](../assembly/04_compiler.md) first.

## The idea

In A4, the C compiler needed 46 ticks to turn a number into decimal digits. A circuit can do that in a single step. So the FPGA must win, right?

**Not always.** The processor has to send the number to the circuit and fetch the answer. I measured this on the board:

| One number | Ticks of the processor |
|---|---|
| C calculates it | **80** |
| The FPGA calculates it, with the way there and back | **351** |

(Both include calling the function and measuring, so C has more than the 46 from A4.)

The circuit needs almost none of these 351 ticks. They are the **way**. It is like driving to a very fast factory to have one screw made.

So do not order one screw. Order a million, and wait at the door. Our big job is: **add up all digits of all numbers from 0 to 65,535.** That is one order, and one answer.

## The result

| The big job | Microseconds | |
|---|---|---|
| C, optimized | **5319** | |
| FPGA, 1 worker | **656** | 8 times faster |
| FPGA, 16 workers | **42** | **127 times faster** |

And the clock of the FPGA is almost 7 times **slower**: 100 MHz against 667 MHz. Why does it win?

- **Everything at the same time.** The processor needs about ten instructions for each digit, one after another. The circuit makes all five digits at once.
- **A production line.** While one number is added, the next one is already being converted. So one worker finishes a number at **every** tick.
- **More workers.** 16 copies of the same circuit do 16 numbers at every tick. The processor has only one of itself for this program.

!!! tip "The rule to remember"
    The FPGA wins if there is **much to calculate and little to carry**. For small and mixed jobs, the processor wins. That is why this chip has both.

## The circuit

### One worker's tool

```verilog
--8<-- "examples/vc1_race/digits.v"
```

This `for` loop is **not** a program that runs. It tells Vivado to build the same small piece 16 times, one behind the other. The whole chain works at once, without a clock.

The method is called **double dabble**. Moving a number to the left doubles it. If a digit is 5 or more, doubling makes at least 10, which does not fit. So you add 3 first, and the
move turns that into 6: the same trick as the 6 in [A2](../assembly/02_count.md#counting-like-a-human).

### The factory

```verilog
--8<-- "examples/vc1_race/digit_factory.v"
```

- **The boss** hands out numbers. With 16 workers, it goes on by 16 at every tick.
- **`generate`** builds 16 workers. Worker `w` always takes `next + w`.
- **Two steps** in each worker, with registers in between, because converting and adding would be too much for one tick. That is the pipeline from [V9](../verilog/09_fade.md#part-5-nearly-too-slow).
- **`valid`** goes along with the numbers and says which results are real. The first ones are still empty, and the last ones come after the boss has finished.

### How C gives orders

The connection is one GPIO block with 32 wires in each direction. **You decide what each wire means:**

| Bits of the order | Meaning |
|---|---|
| 0 to 15 | One single number to convert |
| 16 | 0 = one worker, 1 = 16 workers |
| 28 and 29 | What to answer: the digits, the sum, or "finished" |
| 31 | Go |

Every chip works like this inside. When a manual talks about a "control register", it is such a table.

## Part 1: Build the circuit

1. In Vivado, open your starter project. Use **File > Project > Save As** and name it `factory`. **Why a copy?** Then your starter circuit stays as it is.
2. Click the **Tcl Console** tab, type this with your own folder, and press Enter:

    ```tcl
    source ~/fpga/vc1_race/add_factory.tcl
    ```

    It adds the two Verilog files, puts the factory into the drawing, and connects it. Open the file and compare it with the drawing.

    ![The starter circuit with two more blocks](img/vc1_drawing.png)

3. Click **Generate Bitstream**. It took about four minutes here. **WNS** is 0.4 ns, so there is little to spare.
4. **File > Export > Export Hardware**, with **Include bitstream**.

Look at **Utilization**: the chip is now 20% full. The starter circuit alone uses 7%. The rest is mostly the workers. **More speed costs more space.**

To see the test, run the simulation with `factory_test.v`:

```text
65536 numbers, 0 wrong. The sum of all digits is 1349274
1 workers: 1349274 in 65542 ticks
16 workers: 1349274 in 4102 ticks
```

## Part 2: The program

In Vitis, make a new platform from the new `.xsa`, called `factory_platform`, with **standalone_stdin** and **standalone_stdout** set to `ps7_uart_1`. Then make an application:

| Box | Value |
|---|---|
| Name | `my_race` |
| Platform | `factory_platform` |
| Source file | `~/fpga/vc1_race/main.c` |

```c
--8<-- "examples/vc1_race/main.c"
```

`XPAR_GPIO_FACTORY_BASEADDR` comes from the name of the block in the drawing. You never have to type an address.

## What you should see

| Press | Who works | The display shows about |
|---|---|---|
| **BTN0** | C, **LD0** | `5319` |
| **BTN1** | 1 worker, **LD1** | `0656` |
| **BTN2** | 16 workers, **LD2** | `0042` |

The time is in microseconds, so a smaller number is faster. Your computer gets all results as a message at the start.

This is temporary. To keep it, see [Keep a program after power-off](../store/index.md).

## Now try this

1. **32 workers:** what must change in the Verilog? Do they still fit, and is the timing still met?
2. While the factory works, the processor only waits. Let it do something useful, for example blink an LED.
3. Give the factory another job: how many numbers have the digit sum 20?
4. **A better idea beats both:** each digit from 0 to 9 appears equally often from 0 to 9999. Can you find the sum up to 9999 with a pencil?

## If something goes wrong

| What you see | Fix |
|---|---|
| `XPAR_GPIO_FACTORY_BASEADDR` undeclared | The app uses the old platform. Choose `factory_platform` |
| The program stops at the first big job of the FPGA | The old circuit is loaded, so nobody ever says "finished" |
| The sum is a little too small | `valid` ends too early, and the last numbers are lost |
| WNS is below 0 | Put one more row of registers between the steps, and make `valid` one bit longer |

## Read more (official)

- RealDigital: [Preparing a hardware design for ZYNQ](https://www.realdigital.org/doc/bb16275c20b8e11242bf729bba1439a3)
- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)
- RealDigital: [Project 4: A PWM block](https://www.realdigital.org/doc/6136c69c3acc4bf52bc2653a067e36cc), another own circuit that C controls

**Next:** [VC2: Flappy Bird](02_flappy.md)

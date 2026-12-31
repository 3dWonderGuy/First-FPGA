# C18: Pmod connectors

**You will make:** lights in one connector and buttons in another. You also get a small file
of functions that you can use for any simple module.

**You will learn:** how to use pins that can be both input and output.

!!! note "Test status"
    Run on a rev D board on 2026-12-30, **without a module**. The board drove each of the 23 pins
    high and low and read the right value back. No module has been plugged in yet.

**You need:** for example an 8-LED Pmod and a 4-button Pmod. The pin test needs nothing.

## The idea

A Pmod is a small module that plugs into a 12-pin connector. The board has three connectors: JA, JB and JC.
The pins have no fixed job. Your program decides for each one: **drive** it, or **listen** to it.

| Pins | What they are |
|---|---|
| 1, 2, 3, 4 | Signals |
| 5 | Ground |
| 6 | 3.3 V |
| 7, 8, 9, 10 | Signals |
| 11 | Ground |
| 12 | 3.3 V |

!!! warning "3.3 V only"
    Never connect 5 V to a signal pin. Plug modules in with the power off, and check that pin 1
    of the module meets pin 1 of the board.

## Make it

Use the same clicks as [C1](01_buttons/README.md), steps 1 to 7. This project has **two** files, so
add both:

| Box | Value |
|---|---|
| Name | `my_pmod` |
| Platform | `starter_platform` |
| Source files | `main.c` and `pmod.h` from `~/fpga/c18_pmod` |

**main.c**

```c
--8<-- "examples/c18_pmod/main.c"
```

**pmod.h**

```c
--8<-- "examples/c18_pmod/pmod.h"
```

## What you should see

- A light runs along the LEDs in **JB**. **BTN0** changes its direction.
- Holding button 1 to 4 on the module in **JC** lights LD0 to LD3 on the board.

**No modules? Test the pins.** Unplug everything, open the Serial Monitor and press **BTN3**:

```text
23 pins tested, 0 with a problem
```

## Why it works

- **Why everything starts as input.** If the board and a module both drive one pin, one to 0 and one to
  1, they work against each other. Listening is always safe. The board also has a small resistor in every
  signal line, which limits the damage.
- **Why the pin test works.** Reading gives what is really on the pin, not what we asked for. A pin
  that is shorted to ground would still read 0.
- **Why no Verilog.** The processor has its own input and output pins. The starter circuit
  only leads them to the connectors.
- **Why the numbers start at 54.** The processor has 54 pins of its own, 0 to 53. The ones that go through the
  FPGA come after them.
- **Why JA pin 1 is missing.** It shares chip pin F16 with the sound circuit.

## Which way should I talk to a module?

| The module says | Use |
|---|---|
| LEDs, buttons, switches, relay | This project |
| UART | [How C12 talks to the wireless module](12_bluetooth.md) shows the idea |
| SPI or I2C | [C9](09_level.md) and [C3](03_temperature.md) show the code. The pins need a change in Vivado: lead a second SPI or I2C to the connector |

## If something goes wrong

| What you see | Fix |
|---|---|
| The LEDs of the module stay dark | Is it in JB, the right way around? |
| Buttons in JC seem to press themselves | An input with nothing connected can read anything |
| The pin test reports a problem | Something is still plugged in |

## Read more (official)

- RealDigital: [Circuit drawing of the board](https://www.realdigital.org/downloads/bfea4bfc8ec2d05539fc8e2fa9cd66aa.pdf), page 9
- RealDigital: [The board](https://www.realdigital.org/hardware/blackboard)

Next: [C19: Gyroscope](19_gyro.md)

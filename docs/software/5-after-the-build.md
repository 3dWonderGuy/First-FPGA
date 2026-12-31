# Part V: Did my build work?

"Complete" only means Vivado finished. These four views tell you if the result
is any good, and what to do if it is not.

## Messages: read three kinds, ignore most

![The Messages panel](img/messages.png)

| Kind | Meaning | Do |
|---|---|---|
| **Error** | Stopped | Read the **first** one. Later ones are often caused by it |
| **Critical warning** | Finished, but probably wrong | Always read these |
| **Warning** | Something unusual | Look only if the board misbehaves |

Our starter circuit has 124 warnings and works. Many come from AMD's own blocks.
**Why so many?** Vivado cannot know what you meant, so it mentions everything odd.

**Worth searching for when something is wrong:** *latch* (your Verilog forgot a
case), *multi-driven* (two things drive one wire), *unconnected* (a missing wire).

## Timing: is it fast enough?

![The chip and the timing numbers](img/chip_and_timing.png)

Signals need time to travel through the chip. At 100 MHz, each one must arrive
within 10 ns, before the next tick.

- **WNS** (worst negative slack) is the time left over on the *slowest* path.
  Ours is **3.436 ns**, so there is room.
- **WNS below zero** means some signals arrive late. The circuit may work today
  and fail when the chip is warm. Do not trust it.
- **WHS** is the opposite: did anything arrive *too early*? It must also be zero or more.

**How to fix a negative WNS:** do less work between two clock ticks by storing a
halfway result, or use a slower clock.

## Device: a map of the real chip

The picture above is the silicon. The light blue spots are your circuit. Most of
the chip is empty: the starter circuit uses about 7% of the logic.

- **Why are the parts close together?** Shorter wires are faster, so Vivado
  places connected parts side by side.
- Click a part in **Netlist** to see where it went.

What it is made of:

| Name | What it is | Think of |
|---|---|---|
| **LUT** | A tiny table that can act as any small logic gate | The thinking |
| **Register (FF)** | Remembers one bit until the next tick | The memory |
| **BRAM** | Blocks of memory | A notebook |
| **DSP** | A fast multiplier | A calculator |

## I/O Planning: where the pins are

Open it with **Layout > I/O Planning**.

![The chip from below, with its pins](img/pin_planning.png)

The square is the chip's connections seen as a grid: letters down, numbers
across. **That is where names like H16 come from:** row H, column 16. Copper on
the board joins H16 to the 100 MHz clock, and no software can change that. The
`.xdc` file only tells Vivado what the copper already does.

Need a pin number? Use [Find a pin](../reference/pins.md).

## Read more (official)

- RealDigital: [Synthesis, implementation and bitstream](https://www.realdigital.org/doc/bd6a53089056fc9e2888deabdfcb2a66)
- RealDigital: [A first look at Verilog](https://www.realdigital.org/doc/0bb58d31f393f8a7c6b5ac4a0d84876e)
- AMD: [The Properties window](https://docs.amd.com/r/en-US/ug893-vivado-ide/Using-the-Properties-Window)

Next: [The starter circuit](../starter/README.md)

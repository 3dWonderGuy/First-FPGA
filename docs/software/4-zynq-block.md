# Part IV: Inside the ZYNQ block

Double-click the **ZYNQ7 Processing System** block and a second program opens,
with its own side menu. This is where most first projects fail, including ours.

![The ZYNQ block's overview page](img/zynq_overview.png)

**Why does it exist?** The chip has two halves. The processor half is already
built in silicon: you cannot change its shape, only its settings. The FPGA half
is empty until you fill it. This window holds the settings for the first half.

**What happens to the settings?** They are not part of the circuit. Vivado
writes them into a small start-up program. When the board turns on, that program
sets the clocks, wakes the memory and connects the pins. Only then can your C
code run. Wrong settings mean nothing starts, with no message to tell you why.

On the overview, **green parts can be clicked**. They take you to the matching page.

!!! warning "Always load the board file first"
    A new block has general values, not your board's. **Presets > Apply
    Configuration** loads RealDigital's
    [rev D file](https://github.com/3dWonderGuy/First-FPGA/tree/main/presets).
    Do this before anything else, because it replaces other settings.

## The side menu, page by page

### PS-PL Configuration: the bridges

PS is the processor side, PL is the FPGA side. This page opens doors between them.

| Door | Who starts the conversation | Use it for |
|---|---|---|
| **GP Master** | The processor | C controls your blocks. You need this one |
| **GP Slave** | The FPGA | A block that needs the processor's parts |
| **HP Slave** | The FPGA | Moving lots of data to memory: video, sound |

**The idea:** a master asks and a slave answers. LEDs only answer. HDMI has to
fetch pictures from memory by itself, so it needs an HP door.

### Peripheral I/O Pins: who gets which pin

![The pin chart](img/zynq_pins.png)

The processor has 54 pins of its own, called **MIO 0 to 53**, and more devices
than pins. Each row is a device. Each block shows where it could go. Green is chosen.

**Why can't I choose freely?** The board maker already soldered the flash chip
to MIO 1-6. The chart must match the copper on the board, which is why the board
file sets it.

**What is EMIO?** A way out when a device cannot use MIO: its signals go through
the FPGA to an FPGA pin. The motion sensor works like this. In the chart SPI 0 is
ticked but not green, because it has no MIO pins.

### MIO Configuration: the same pins as a list

This is the same information with more detail: voltage, speed and pull-up for
each pin. Come here to turn on **EMIO GPIO** (under I/O Peripherals > GPIO),
which our Pmod connectors use.

**Bank voltage** must match the board, here 3.3 V. It tells the chip what counts
as "on".

### Clock Configuration: the heartbeat

![The clock page](img/zynq_clocks.png)

The board gives the processor one clock of 33.33 MHz. This page multiplies and
divides it to make the others.

- **FCLK_CLK0** goes to the FPGA. Ours is **100 MHz**, so one tick is 10 ns.
- That number is why our Verilog counts to 100,000 to wait one millisecond.
- If you change it, every delay in your Verilog changes too.
- **Actual** may differ from **Requested**, because not every number can be made
  by dividing.

### DDR Configuration: the main memory

![The memory page](img/zynq_memory.png)

These values describe the memory chip on the board: how wide it is, how big, and
how many nanoseconds each step needs.

**Why so picky?** Memory has no way to say "that was too fast". It just returns
wrong data. On this project's first try, 9 months earlier, the width was 32 bits
and the board has 16. The most likely result: the start-up program stopped
before it could load anything. Vivado gave no error, because it cannot see your board.

### SMC Timing Calculation

Only for an older kind of memory that this board does not have. Skip it.

### Interrupts: tap me on the shoulder

Without interrupts, C must keep asking "was the button pressed?". With them, a
block says "now!" and the processor stops to look. **Fabric Interrupts** lets
blocks in the FPGA do that. The starter circuit connects the switches and buttons
this way, ready for a later project.

## Quick answers

| I want to | Go to |
|---|---|
| Get messages on the computer | MIO: UART 1 on pins 48-49 |
| Start from flash | MIO: Quad SPI |
| Use an FPGA block from C | PS-PL: GP Master 0 |
| Change the FPGA's clock | Clock: PL Fabric Clocks |
| Reach a Pmod from C | MIO: GPIO > EMIO GPIO |

## Read more (official)

- [Preparing hardware for ZYNQ](https://www.realdigital.org/doc/bb16275c20b8e11242bf729bba1439a3): the same block, step by step
- [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a): processor pins and FPGA pins compared
- [Exceptions and interrupts](https://www.realdigital.org/doc/8b750b01bd4c6e2d2f217eb835fd8ee7), then the [interrupt controller](https://www.realdigital.org/doc/87be521204ed2c4447d567b666961ce8)

Next: [Part V: Did my build work?](5-after-the-build.md)

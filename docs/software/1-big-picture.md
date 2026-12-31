# Part I: The big picture

## One chip, two halves

| Half | What it does | You make it with |
|---|---|---|
| **Processor** (ARM) | Runs a program, one instruction after another | C, in **Vitis** |
| **FPGA** | Becomes a circuit that you design | Verilog or drawn blocks, in **Vivado** |

Some parts of the board are wired to the processor, others to the FPGA.
[Every part on the board](../board_parts.md) shows which is which.

## Two programs, two jobs

- **Vivado** makes the circuit.
- **Vitis** makes the C program and loads it on the board.

You need Vivado only when the **circuit** changes. If you change only C code,
stay in Vitis.

## How the files travel

```text
Vivado:  your design  -->  .bit (circuit)  -->  .xsa (circuit + board settings)
                                                  |
Vitis:                      platform  <-----------+
                               |
             main.c  -->  application  -->  .elf (program)
                                              |
             fsbl.elf + .bit + .elf  -->  BOOT.bin  -->  flash or SD card
```

| File | What it is |
|---|---|
| `.v` | Verilog: a circuit you wrote |
| `.xdc` | Which chip pin each signal uses |
| `.bit` | The finished circuit |
| `.xsa` | The circuit and processor settings, packed for Vitis |
| `.elf` | A finished program |
| `fsbl.elf` | The bootloader: the small program that starts everything at power-on |
| `BOOT.bin` | Everything in one file, ready to store on the board |

## Words you will see

| Word | Meaning |
|---|---|
| **PS** | Processing System: the processor half |
| **PL** | Programmable Logic: the FPGA half |
| **MIO** | Pins wired to the processor |
| **AXI** | The connection between the processor and your circuit |
| **GPIO** | Simple on/off pins |
| **JTAG** | Loading over the USB cable, for testing |
| **QSPI** | The flash memory that keeps your program |
| **Platform** | In Vitis: a description of your circuit and board |
| **BSP** | Ready-made C code for the parts in your platform |

## Temporary or permanent

- **Run** loads over USB. It is quick, and gone when the power goes off.
- **Program Flash** stores it. See [Keep a program after power-off](../store/index.md).

## Read more (official)

- RealDigital: [Getting started](https://www.realdigital.org/doc/102e3f5487f71e35dce2c3c3e745379f)
- RealDigital: [Blackboard introduction](https://www.realdigital.org/doc/30280f10e43c47ef6966d0f59a70bde9)

Next: [Part II: The Vitis window](2-vitis.md)

# Part III: The Vivado window

Vivado feels confusing because it is not one program. It is five tools that
share a window. Once you see which tool you are in, most buttons make sense.

This page gives you the ideas. To look up a button, use [III a: the main window](3a-buttons.md),
[III b: the simulator](3b-simulator.md) and [III c: the chip and the board](3c-chip-and-board.md).

![The Vivado window with seven numbered areas](img/vivado.png)

## The one idea to keep

Vivado changes your design step by step, from *what you mean* to *what the chip does*:

| Form | Question it answers | Where you see it |
|---|---|---|
| **Source** | What do I want? | Sources, Diagram |
| **Elaborated** | What did Vivado understand? | Open Elaborated Design |
| **Synthesized** | Which chip parts does it need? | Open Synthesized Design |
| **Implemented** | Where does each part sit, and is it fast enough? | Open Implemented Design |
| **Bitstream** | The switch settings for the chip | The `.bit` file |

**Why so many steps?** A C compiler makes a list of instructions for a processor
that already exists. Vivado has to *build* the machine: choose parts, place
them on the chip and run wires between them. Each step can fail for its own
reason, so each one has its own view.

The **Flow Navigator** on the left is this list, top to bottom. When a build
fails, the step where it stopped tells you what kind of mistake to look for:

| Stopped at | Usual reason |
|---|---|
| Elaboration or synthesis | A mistake in the Verilog: spelling, a missing file, wrong widths |
| Implementation | It does not fit, or two things want the same pin |
| Bitstream | A pin has no place or no voltage set in the `.xdc` file |

## Why the panels keep changing

The panels follow the design that is open. With a drawing open you get
**Diagram** and **Address Editor**. With an implemented design open you get
**Device** and **Timing**. Nothing is lost: click another line in the Flow
Navigator to go back. **Layout > Reset Layout** repairs a messy window.

## Sources: more than a file list

- **The order shows what is inside what.** The top file is the whole chip. Its
  outputs are real pins. Everything below it is a part inside.
- **The bold name is the "top".** If the wrong file is bold, Vivado builds the
  wrong thing and may still say it succeeded. Fix: right-click, **Set as Top**.
- **Design Sources** become hardware. **Constraints** are not hardware. They are
  promises about the outside world: which pin, which voltage, how fast the clock is.
- **Simulation Sources** never reach the chip. They only test it on the computer.

**Why a wrapper?** Vivado can only build Verilog or VHDL, and a drawing is
neither. **Create HDL Wrapper** writes a small Verilog file that contains your drawing.

## Block design: drawing instead of typing

![The starter circuit as a drawing](../starter/img/drawing.png)

- **Thick lines** are *interfaces*: many wires with one name. AXI, the road
  between the processor and your blocks, is dozens of wires.
- **Thin lines** are single signals, such as a clock.
- **The block with crosses** sends each request to the right block, like a
  mail sorter. **Run Connection Automation** adds it for you.
- **Processor System Reset** keeps every block still until the clock is steady.
- **Validate Design (F6)** checks that both ends of each wire agree. It cannot
  know if the circuit does what you want.

### Address Editor: where C meets hardware

![The Address Editor](img/address_editor.png)

This small tab is the most important link between Vivado and Vitis.

To the processor, everything is memory. Each block gets a range of addresses,
like a house number. When C writes to `0x4120_0000`, the number does not go to
memory. It goes to the LED block, and the LEDs change.

That is why you must export the hardware again after you change the drawing: the
`.xsa` file carries these addresses to Vitis. An old one makes C knock on the wrong door.

## Tcl Console: the real Vivado

Every button types a command here for you. Click something and watch.
**Why care?** It shows what a button really did, and you can save the commands
and repeat a hundred clicks at once. The [starter circuit](../starter/README.md) uses this.

## Read more (official)

- RealDigital: [Your first Vivado project](https://www.realdigital.org/doc/4ddc6ee53d1a2d71b25eaccc29cdec4b), made for the Blackboard
- RealDigital: [Controlling LEDs with switches](https://www.realdigital.org/doc/e3f19ac552a3f11020a8db62c525b2c4), a second lesson with Verilog
- RealDigital: [IP Integrator](https://www.realdigital.org/doc/5d91d176541c7ce2639afe249e6783ea), about drawings
- RealDigital: [The simulator](https://www.realdigital.org/doc/8b5ffef81fd0d0a8ab8554ad6cffa863)
- AMD: [Using the windows](https://docs.amd.com/r/en-US/ug893-vivado-ide/Using-Windows), the full manual (UG893)

RealDigital's lessons use older versions, so some buttons look different.

Next, every button in detail: [Part III a: Vivado, button by button](3a-buttons.md).
Or go on with [Part IV: Inside the ZYNQ block](4-zynq-block.md).

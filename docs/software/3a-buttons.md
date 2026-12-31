# Part III a: Vivado, button by button

[Part III](3-vivado.md) explained the ideas. This page is for looking things up: what a button does, **why** it exists, and whether you need it.

Three pages belong together:

| Page | For |
|---|---|
| **This one** | The main window and drawings |
| [III b: The simulator](3b-simulator.md) | Looking at waves |
| [III c: The chip and the board](3c-chip-and-board.md) | Finished designs, reports and loading |

!!! tip "Two tricks that help everywhere"
    **Hover:** keep the mouse still on a button for a second, and its name appears.
    **Quick Access:** type a word into the box at the top of the window, such as `power`, and Vivado finds the command.

## The Flow Navigator

This is the list on the left. You work through it from top to bottom.

| Line | What it does | Why it exists | You need it |
|---|---|---|---|
| **Settings** | Chip, top file, options | See [below](#settings) | Rarely |
| **Add Sources** | Brings files in, or makes new ones | Vivado only builds files that it knows | Every project |
| **Language Templates** | Finished pieces of Verilog and constraints to copy | Nobody remembers all of it | When you forget how |
| **IP Catalog** | All finished blocks from AMD | For projects **without** a drawing. In a drawing, use **+** | Rarely |
| **Create Block Design** | An empty sheet | | With a processor or drawing |
| **Open Block Design** | Opens your sheet | | Often |
| **Generate Block Design** | Turns the drawing into files | **Generate Bitstream** does it for you | Rarely |
| **Run Simulation** | Tests on the laptop | A mistake here costs seconds, on the board hours | Often |
| **Run Linter** | Reads your Verilog and looks for typical mistakes | Finds some mistakes before a long build | Try it when something is strange |
| **Open Elaborated Design** | Draws your Verilog as gates | Shows what Vivado **understood** | Good for learning, as in [V2](../verilog/02_gates.md) |
| **Run Synthesis** | Chooses the parts of the chip | | Bitstream does it for you |
| **Run Implementation** | Gives every part a place and lays the wires | | Bitstream does it for you |
| **Generate Bitstream** | Makes the file for the chip, and **all the steps before it** | | Every project |
| **Open Hardware Manager** | Talks to the board | | Every project |

**So why are there so many buttons, if the last one does everything?** A big design can take hours. Then you want to stop after synthesis, look at it, and correct it before you go on. Your projects take a few minutes, so you can always click **Generate Bitstream**.

## The row of icons at the top

![The icons](img/t_toolbar.png)

From left to right:

| Icon | Name | Good to know |
|---|---|---|
| Folder | **Open** | Files and projects |
| Curved arrows | **Undo** (Ctrl+Z), **Redo** (Ctrl+Shift+Z) | Works in drawings too |
| Two sheets, filled sheets, cross | **Copy**, **Paste**, **Delete** | |
| Green triangle | **Run** | A menu with synthesis and implementation |
| Arrow with 01 10 | **Generate Bitstream** | The same as on the left |
| Σ | **Project Summary** | The overview, if you closed it |
| Last three | **Unhighlight All**, **Unmark All**, **Unselect All** | Take colours and marks away. They change nothing in your design |

The row changes with what is open. In the simulator you get play buttons, and with a finished design a clock for timing.

## Sources

![The Sources window](img/t_sources.png)

| What | Means |
|---|---|
| **+** | Add Sources |
| Bold name | The top: this is what goes into the chip |
| A second file that is not inside the top | It is there, but **not** used on its own. Here, `display` is also used inside the drawing |
| **Hierarchy** | What is inside what. Use this one |
| **Compile Order** | Which file is read first. Vivado finds it alone |
| **Libraries**, **IP Sources** | The same files in another order |

## The bottom tabs

| Tab | Question it answers |
|---|---|
| **Tcl Console** | What did this button really do? |
| **Messages** | What went wrong? Begin with the first **Error** |
| **Log** | Everything, unsorted. Only if Messages is not enough |
| **Reports** | All reports as files |
| **Design Runs** | Is it finished, and is it good? |

### Design Runs

![The Design Runs tab](img/t_runs.png)

| Column | Means | Good |
|---|---|---|
| **WNS** | Time left on the slowest path | 0 or more |
| **TNS** | All lateness added up | 0.000 |
| **WHS**, **THS** | The same for "too early" | 0 or more, and 0.000 |
| **Total Power** | An estimate in watts | |
| **Failed Routes** | Wires that found no way | 0 |

One look at this row after each build is enough: **WNS not red, Failed Routes 0.**

### What does "Out-of-date" mean?

An orange dot and **Out-of-date** mean: **you changed something after the build.** The result is still there and still works. But it belongs to the older version.

- You want the change on the board: click **Generate Bitstream** again.
- You only looked, or you copied the project: it does not matter.
- If you open an old result, Vivado asks **OK to open the out-of-date design?** **Yes** is harmless.

This is a common trap: you change the Verilog, click **Program Device**, and the board does the old thing. Look at the top right corner first.

## "My window is gone"

![The Window menu](img/t_window.png)

Every window has a small **x**, and it is easy to hit. Nothing is deleted:

- One window: open it again in the **Window** menu.
- Everything: **Layout > Reset Layout**.

The four little signs in the corner of each window are **help**, **minimize**, **maximize** and **float**. If a window fills everything, click the same place again.

## The drawing

![The icons of the drawing](img/t_bdbar.png)

| Name | Key | Why |
|---|---|---|
| **Zoom In**, **Zoom Out**, **Zoom Fit** | Ctrl+=, Ctrl+-, Ctrl+0 | Lost? Zoom Fit |
| **Select Area** | | Take several blocks with one rectangle |
| **Auto-fit Selection** | | The view follows what you click |
| **Search** | Ctrl+F | Finds a block by name |
| **Collapse All**, **Expand All** | | Closes and opens the boxes in boxes |
| **Add IP** | Ctrl+I | A new block |
| **Make External** | Ctrl+T | Leads a pin out of the chip |
| **Customize Block** | | The settings. A double-click does the same |
| **Validate Design** | F6 | Checks the wires. Do it before every build |
| **Pin blocks and ports** | | They stay where you put them |
| **Regenerate Layout** | | Tidies up. Changes no wire |
| **Optimize Routing** | | Tidies only the lines |

### Right-click on a block

![The menu of a block](img/t_blockmenu.png)

| Line | Use it for |
|---|---|
| **Add Module...** | Your own Verilog file as a block |
| **IP Documentation** | The manual for exactly this block. Better than searching the web |
| **Create Hierarchy...** | Puts several blocks into one box, as in [D2](../drawing/02_adder4.md) |
| **Create Comment** | A note on the sheet |
| **Create Port...** | A pin of the chip by hand |
| **Orientation** | Turns a block around |
| **Highlight** | Colours a block, so you can follow it |
| **Save as PDF File...** | Your drawing for printing |

## Settings

![The Settings window](img/t_settings.png)

The upper half is for **this project**, the lower half for **Vivado itself**.

| Page | Change it when |
|---|---|
| **General > Project device** | You chose the wrong chip. It must be `xc7z007sclg400-1` |
| **General > Top module name** | The wrong file is the top |
| **Simulation** | The simulation should run longer than 1 µs by itself, see [III b](3b-simulator.md) |
| **Synthesis**, **Implementation** | You need other strategies for speed. Not for these projects |
| **Bitstream** | You need other file formats. Not for these projects |
| **Text Editor** | The letters are too small |

## You can ignore these

They are for large teams or other chips. Knowing that is worth as much as knowing the buttons:

**Create Interface Definition**, **Enable Dynamic Function eXchange**, **Associate ELF Files**, **Compile Simulation Libraries**, **Vivado Store**, **Create Runs**, **Report QoR ...**, and everything with **Pblock**.

## Read more (official)

- RealDigital: [Your first Vivado project](https://www.realdigital.org/doc/4ddc6ee53d1a2d71b25eaccc29cdec4b)
- AMD: [Using the windows](https://docs.amd.com/r/en-US/ug893-vivado-ide/Using-Windows), the full manual

Next: [Part III b: The simulator](3b-simulator.md)

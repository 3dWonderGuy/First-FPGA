# Part II: The Vitis window

This is where you spend most of your time when you write C.

![The Vitis window with six numbered areas](img/vitis.png)

| Area | What it is for |
|---|---|
| **1. Side bar** | Switches the left side. House: your projects. Magnifier: search. Bug: running programs, and where you **stop** them |
| **2. Vitis Explorer** | Your projects. Open **Sources** to find `main.c` |
| **3. Flow** | The buttons you use most. See below |
| **4. Editor** | Where you change code. Save with Ctrl+S |
| **5. Bottom panel** | Build results, errors and messages from the board |
| **6. Vitis menu** | Program Flash, Create Boot Image, Serial Monitor |

## The Flow buttons

**Always check Component first.** The buttons act on whatever is selected there.

| Button | What it does | When |
|---|---|---|
| **Component** | Chooses which project the buttons use | Before anything else |
| **Build** | Turns your code into a program. A green check means it worked | After every change |
| **Run** | Loads it over USB and starts it | To test |
| **Debug** | Loads it, but lets you pause and step through lines | To find a mistake |
| **Create Boot Image** | Packs everything into `BOOT.bin` | Before storing in flash |

## Two kinds of project

- **Platform** (green icon): describes the board and circuit. Make one for each
  circuit, then reuse it.
- **Application** (grey chip icon): your C program. It sits on a platform.

## The bottom tabs

| Tab | Shows |
|---|---|
| **Output** | What Build and Program Flash are doing |
| **Problems** | Errors in your code |
| **Debug Console** | Opens by itself when you click Run. Usually empty |
| **/dev/ttyUSB1** | Messages from the board, after you open **Vitis > Serial Monitor** |

!!! tip "No messages?"
    After Run, Vitis jumps to **Debug Console**. Click the **/dev/ttyUSB1** tab
    to see your messages.

## Stop a running program

Click the **bug icon**, then the **red square**, then the house icon to go back.
If you skip this, Vitis may say "A debug session is running".

## Ignore for now

HLS, AI Engine, Versal, PS Trace, CDO and the icons on the right side. They are
for other chips or advanced work.

## Read more (official)

- RealDigital: [Creating a new Vitis project](https://www.realdigital.org/doc/1ea17599778722bbec279c5d2a61e9a8)
- RealDigital: [Combined ARM and FPGA projects](https://www.realdigital.org/doc/bbb1271b5a05c6370d7c3849f61faf95)

Next, every button in detail: [Part II a: Vitis, button by button](2a-vitis-buttons.md).
Then [Part III: The Vivado window](3-vivado.md), or go straight to
[your first C project](../c/01_buttons/README.md).

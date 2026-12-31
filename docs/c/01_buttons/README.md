# C1: Buttons and a colour LED

**You will make:** BTN4 changes the colour of LD8, BTN5 turns it off, and each
press sends a message to your computer.

**You will learn:** making a C project, Build, Run, reading a button, and seeing
messages. You do not need Vivado.

!!! note "Test status"
    Built and run on a rev D board with Vitis 2026.1 on 2026-12-29. The start
    message arrives and LD8's red pin turns on. The button presses are still to
    be confirmed by hand. "LD8" is the name in RealDigital's code; the name
    printed on your board may be different.

## Before you start

- Board on, USB connected, **JP2 on JTAG**.
- Open Vitis with the workspace `~/fpga/guide_demo/vitis_ws`. It
  already has the `platform` this uses. To make your own, follow the
  [full first project](../../gui_guide/README.md) once.
- The code is in `~/fpga/c01_buttons/main.c`, and
  [further down this page](#the-code).

## 1. Make the project

Use **File > New Component > Application**. Name it `my_buttons` and click
**Next**.

![Name the application](img/1.png)

## 2. Choose the platform

Click **platform**, then **Next**, then **Next** again.

![Choose the platform](img/2.png)

## 3. Add the code

Click the page icon with a **+** and pick `main.c`. Click **Next**, then
**Finish**.

![Add main.c](img/3.png)

## 4. Look at the code

Open **Sources** and double-click **main.c**. The boxed lines are the pin numbers.

![main.c in the editor](img/4.png)

## 5. Build

Check that **Component** is your project. Click **Build** and wait for the green
check.

![Build](img/5.png)

## 6. Open the Serial Monitor

This shows messages from the board. Use **Vitis > Serial Monitor**.

![The Serial Monitor menu](img/6.png)

Pick **/dev/ttyUSB1 (Xilinx)**.

![Pick the port](img/7.png)

Pick **115200**.

![Pick the speed](img/8.png)

## 7. Run

Click **Run** and wait about 15 seconds. Vitis jumps to Debug Console, so click
the **/dev/ttyUSB1** tab again.

![The message from the board](img/9.png)

**You should see** `Ready. BTN4 = next colour, BTN5 = off`, and LD8 should be
red. Press BTN4 and BTN5.

## The code

```c
--8<-- "examples/c01_buttons/main.c"
```

## How it works

- **`XGpioPs`** is the ready-made code for pins wired to the processor.
- **Direction** says whether a pin is an input (`0`) or an output (`1`).
- **`new4 && !old4`** means "down now, but not last time". Without it, holding
  the button would count many presses.
- **`usleep(20000)`** waits 20 milliseconds. A button's metal contacts bounce
  for a moment, and this skips over it.

## Now try this

1. Make BTN4 go through yellow too. Yellow is red and green together.
2. Make BTN5 turn the light back on if it is off.
3. Count the presses and print the number: `xil_printf("%d\r\n", count);`
4. Make LD8 blink while BTN4 is held down.

## If something goes wrong

| What you see | Fix |
|---|---|
| "A debug session is running" | Stop the last run: bug icon, then red square |
| No messages | Click the **/dev/ttyUSB1** tab, then Run again |
| Run does nothing | Check the board is on and JP2 is on JTAG |

Want to keep it after power-off? See
[Keep a program after power-off](../../store/index.md).

## Why it is done this way

- **Why the program never ends.** There is no Windows or Linux on the board to go
  back to. If `main` finished, nobody would be watching the buttons.
- **Why set a direction first.** The same pin can listen or drive. The chip cannot
  know which one you want, and both at once would fight.

## Read more (official)

- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)

Next: [C2: Talk to the board](../02_keyboard.md)

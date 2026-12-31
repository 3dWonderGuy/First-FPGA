# Quick guide: change the LEDs and store it on the board

Change the program, test it, and store it on the Blackboard, all in the Vitis window. Red boxes show what to click or check.

## Before you start

- Plug in the T7 drive and the board's USB cable, and turn the board on.
- Open Vitis and choose the workspace `~/fpga/guide_demo/vitis_ws`.
- The files for this project are in `~/fpga/leds`.

## 1. Change the code

Open `main.c` (under blink_app > Sources). Change the lines in the box, then save with Ctrl+S. `LD(0)` is LD0 and `LD(9)` is LD9. Join several with `|`, for example `LD(0) | LD(9)`. `WAIT_US` is the time in millionths of a second.

![Change the code](img/01.png)

## 2. Build

In FLOW, check that Component says **blink_app**, not platform. Click **Build** and wait for the green check.

![Build](img/02.png)

## 3. Stop the last Run

Skip this if nothing is running. Click the **bug icon**, then the **red square**. Then click the house icon at the top left to go back.

![Stop the last Run](img/03.png)

## 4. Run (quick test)

With the board on and USB in, click **Run**. This is temporary: it is gone when the board turns off. Happy with it? Stop it again (step 3) before going on.

![Run (quick test)](img/04.png)

## 5. Create Boot Image

Click **Create Boot Image** in FLOW. The three parts on the left are filled in for you. Type `~/fpga/leds/boot.bif` and `~/fpga/leds/BOOT.bin` in the two boxes, then click **Create Image**.

![Create Boot Image](img/05.png)

## 6. Open Program Flash

First set the board up: turn it off, put jumper **JP2 on JTAG**, turn it on. Then use the menu **Vitis > Program Flash...**

![Open Program Flash](img/06.png)

## 7. Write it to the board

Image File: `~/fpga/leds/BOOT.bin`. Offset: `0`. Flash Type: `qspi-x4-single`. Tick **Verify after flash**. Click **Program**. This replaces the program that is in the flash now.

![Write it to the board](img/07.png)

## 8. Check it worked

Wait about a minute for **Flash Operation Successful**. Then turn the board off, move **JP2 to QSPI** (the middle), and turn it on. Your program now starts by itself.

![Check it worked](img/08.png)

## Only if the circuit changed

All ten LEDs are already connected, so LED patterns never need this. If you make a new circuit in Vivado, open the platform settings, click **Switch / re-read XSA**, pick the new `.xsa`, build **platform**, then build **blink_app**.

![Only if the circuit changed](img/09.png)

## If something goes wrong

- **"A debug session is running":** do step 3, then Run again.
- **No blinking after power-on:** check JP2 is on QSPI, then turn the board off and on.
- **Program Flash fails:** check JP2 is on JTAG and that you turned the board off and on after moving it.
- **Starting from nothing:** use the full 45-step guide in `docs/gui_guide`.

## Read more (official)

- RealDigital: [Creating a new Vitis project](https://www.realdigital.org/doc/1ea17599778722bbec279c5d2a61e9a8)
- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)

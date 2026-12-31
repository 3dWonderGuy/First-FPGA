# Guide 6: six LEDs in ARM assembly

You write the program in the processor's own language. LD0, LD2 and LD4 swap with LD1, LD3 and LD5 every half second.

Red boxes show what to click or check.

## Before you start

- File: `~/fpga/asm6/main.S`. 
- This uses the ten-LED circuit that is already in the workspace, so you do not need Vivado.
- The finished example is `asm6_app`. Use another name, such as `my_asm6`, for your own.
- **The idea:** the LEDs are at address `0x41200000`. Writing a number there turns them on or off, one bit for each LED.

## Part 1: make the program in Vitis

### 1. New application

Open Vitis with the workspace `~/fpga/guide_demo/vitis_ws`. Use **File > New Component > Application**.

![New application](img/01.png)

### 2. Name it

Name: `my_asm6`. Click **Next**.

![Name it](img/02.png)

### 3. Choose the platform

Pick **platform**, the one with the ten-LED circuit. Click **Next**, then **Next** again.

![Choose the platform](img/03.png)

### 4. Add main.S

Click the page icon with a **+** and pick `~/fpga/asm6/main.S`. Click **Next**, then **Finish**.

![Add main.S](img/04.png)

### 5. Read the code

Open Sources and double-click **main.S**. The boxed lines are the ones to change: the two patterns (one digit per LED, LD0 is the last digit) and the wait time.

![Read the code](img/05.png)

### The instructions you will see

`ldr r4, =LED_ADDR` puts the LED address in register r4. `mov r0, #PATTERN_A` puts the pattern in r0. `str r0, [r4]` writes r0 to that address, and the LEDs change. `bl usleep` calls the wait function. `b loop` jumps back to the start.

### 6. Build

Check that Component is your app. Click **Build** and wait for the green check.

![Build](img/06.png)

### 7. Run (quick test)

Put JP2 on JTAG with the board on, and click **Run**. This is temporary.

![Run (quick test)](img/07.png)

### 8. Stop the test

Click the **bug icon**, then the **red square**, then the house icon to go back.

![Stop the test](img/08.png)

## Part 2: store it in internal memory (flash)

### How a program gets into internal memory

Your chip forgets its circuit when the power goes off, and it cannot load one from flash by itself. At power-on the processor runs a small **bootloader** that does the loading. So you pack these into one file, in this order: 1. the bootloader (`fsbl.elf`), 2. your circuit (`.bit`), 3. your program (`.elf`). Then you write that one file, `BOOT.bin`, to the flash.

### 9. Create the boot image

Click **Create Boot Image** in FLOW. After a few seconds the three parts fill in by themselves. Type `~/fpga/asm6/boot.bif` and `~/fpga/asm6/BOOT.bin`, then click **Create Image**.

![Create the boot image](img/09.png)

### 10. Open Program Flash

**Board first:** turn it off, put jumper **JP2 on JTAG**, turn it on, and keep USB connected. Then use the menu **Vitis > Program Flash...**

![Open Program Flash](img/10.png)

### 11. Write it to internal memory

Image File: `~/fpga/asm6/BOOT.bin`. **Check this every time:** the form can remember the last project. Offset: `0`. Tick **Verify after flash**. Click **Program**. This replaces what is in flash now. If **Program** stays grey and it says "Flash type is not specified", open the **Flash Type** list and pick `qspi-x4-single` again.

![Write it to internal memory](img/11.png)

### 12. Wait for "Flash Operation Successful"

It takes about a minute.

![Wait for "Flash Operation Successful"](img/12.png)

### 13. Start it from internal memory

Turn the board off. Move **JP2 to QSPI** (the middle). Turn it on. Your program starts by itself, with no computer needed. To load something new later, put JP2 back on JTAG.

## Good to know

- **"A debug session is running":** stop the last Run first (bug icon, red square).
- **Program Flash fails:** check JP2 is on JTAG, and that you turned the board off and on after moving it.
- **Nothing after power-on:** check JP2 is on QSPI, then turn the board off and on.
- **Vivado says "valid license was not found":** you are on a new Wi-Fi network. See `HANDOFF.md`.

## Why it is done this way

- **Why learn it.** Every C line becomes instructions like these. You see what the
  processor really does, one small step at a time.

## Read more (official)

- RealDigital: [Processor modes](https://www.realdigital.org/doc/6f6b0326edcd76735fc5f7a94637ea41)
- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)

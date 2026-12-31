# Guide 3: three LEDs with circuit logic

You write a circuit in Verilog. One light moves across LD0, LD1 and LD2. There is no C code.

Red boxes show what to click or check.

## Before you start

- Files: `~/fpga/logic3` (`chase3.v` is the circuit, `pins.xdc` says which chip pins the LEDs use).
- The finished example is `~/fpga/logic3_gui`. Use another name, such as `my_logic3`, for your own.

## Part 1: make the circuit in Vivado

### 1. Name the project

In Vivado click **New Project**, then **Next** if there is a welcome page. Name: `my_logic3`. Location: `~/fpga`. Click **Next**.

![Name the project](img/01.png)

### 2. Project type

Keep **RTL Project** and tick **Do not specify sources at this time**. Click **Next**.

![Project type](img/02.png)

### 3. Choose the chip

Search for `xc7z007sclg400-1`, click it in the list, then **Next** and **Finish**.

![Choose the chip](img/03.png)

### 4. Add the circuit file

Click **Add Sources**. Choose **design sources**. Click **Next**, then **Add Files**.

![Add the circuit file](img/04.png)

### 5. Pick chase3.v

File name: `~/fpga/logic3/chase3.v`. Click **Open**, then **Finish**.

![Pick chase3.v](img/05.png)

### 6. Add the pin file

Click **Add Sources** again, but choose **constraints**. Add `~/fpga/logic3/pins.xdc`. Click **Finish**.

![Add the pin file](img/06.png)

### 7. Look at the code

Open Design Sources and double-click **chase3**. To change the speed, change `STEP`: 100,000,000 is one second. Save with Ctrl+S.

![Look at the code](img/07.png)

### 8. See the circuit you wrote (optional)

Click **Open Elaborated Design**, then OK. Vivado draws your code as hardware: a counter on the left, the LED register on the right. Close it with the X at the top right.

![See the circuit you wrote (optional)](img/08.png)

### 9. Build it

Click **Generate Bitstream**, then **Yes**, then **OK** in the next box. It takes 1 to 3 minutes.

![Build it](img/09.png)

## Part 2: quick test

### 10. Open Hardware Manager

When it says the bitstream is complete, choose **Open Hardware Manager** and click **OK**.

![Open Hardware Manager](img/10.png)

### 11. Connect to the board

**Board first:** turn it off, put jumper **JP2 on JTAG**, turn it on, and keep USB connected. Click **Open target**, then **Auto Connect**.

![Connect to the board](img/11.png)

### 12. Quick test

Click **Program device**. The bitstream file is normally filled in for you: `my_logic3.runs/impl_1/chase3.bit` inside your project. Click **Program**. The LEDs start now. This is temporary: it is gone when the board turns off.

![Quick test](img/12.png)

## Part 3: store it in internal memory (flash)

### How a program gets into internal memory

Your chip forgets its circuit when the power goes off, and it cannot load one from flash by itself. At power-on the processor runs a small **bootloader** that does the loading. So you pack these into one file, in this order: 1. the bootloader (`fsbl.elf`), 2. your circuit (`.bit`). Then you write that one file, `BOOT.bin`, to the flash. You need the bootloader **even though this project has no C code**.

### 13. Open Create Boot Image

Open **Vitis** with the workspace `~/fpga/guide_demo/vitis_ws`. Use the menu **Vitis > Create Boot Image > Zynq**.

![Open Create Boot Image](img/13.png)

### 14. Add the bootloader

Click the small **+** above the list. Type `~/fpga/starter_files/fsbl.elf`. Type stays **bootloader**. Click **OK**.

![Add the bootloader](img/14.png)

### 15. Add your circuit

Click **+** again. Type `~/fpga/logic3/chase3.bit`. Type is **datafile**. Click **OK**.

![Add your circuit](img/15.png)

### 16. Create the image

The list must show the bootloader **first**, then the circuit. Type `~/fpga/logic3/boot.bif` and `~/fpga/logic3/BOOT.bin`, then click **Create Image**.

![Create the image](img/16.png)

### 17. Open Program Flash

**Board first:** turn it off, put jumper **JP2 on JTAG**, turn it on, and keep USB connected. Then use the menu **Vitis > Program Flash...**

![Open Program Flash](img/17.png)

### 18. Write it to internal memory

Image File: `~/fpga/logic3/BOOT.bin`. **Check this every time:** the form can remember the last project. Offset: `0`. Tick **Verify after flash**. Click **Program**. This replaces what is in flash now. If **Program** stays grey and it says "Flash type is not specified", open the **Flash Type** list and pick `qspi-x4-single` again.

![Write it to internal memory](img/18.png)

### 19. Wait for "Flash Operation Successful"

It takes about a minute.

![Wait for "Flash Operation Successful"](img/19.png)

### 20. Start it from internal memory

Turn the board off. Move **JP2 to QSPI** (the middle). Turn it on. Your program starts by itself, with no computer needed. To load something new later, put JP2 back on JTAG.

## Good to know

- **Using your own project:** the `.bit` file is in `my_logic3/my_logic3.runs/impl_1/chase3.bit`. Type that path when you add your circuit.
- **"A debug session is running":** stop the last Run first (bug icon, red square).
- **Program Flash fails:** check JP2 is on JTAG, and that you turned the board off and on after moving it.
- **Nothing after power-on:** check JP2 is on QSPI, then turn the board off and on.
- **Vivado says "valid license was not found":** you are on a new Wi-Fi network. See `HANDOFF.md`.

## Why it is done this way

- **Why there is no processor here.** The circuit *is* the program. All its parts
  work at the same moment, on every tick of the clock.
- **Why it counts so high.** The clock ticks 100 million times a second. Without a
  counter to slow it down, you would see all the LEDs glow at once.

## Read more (official)

- RealDigital: [Your first Vivado project](https://www.realdigital.org/doc/4ddc6ee53d1a2d71b25eaccc29cdec4b)
- RealDigital: [Controlling LEDs with switches](https://www.realdigital.org/doc/e3f19ac552a3f11020a8db62c525b2c4)
- RealDigital: [A first look at Verilog](https://www.realdigital.org/doc/0bb58d31f393f8a7c6b5ac4a0d84876e)

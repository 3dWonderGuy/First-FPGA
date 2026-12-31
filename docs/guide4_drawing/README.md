# Guide 4: four LEDs by drawing a circuit

You draw this circuit with ready-made blocks. LD0 to LD3 count in binary from 0 to 15. There is no code at all.

Red boxes show what to click or check.

## Before you start

- File: `~/fpga/draw4/pins.xdc`.
- The finished example is `~/fpga/draw4_gui`. Use another name, such as `my_draw4`, for your own.

## Part 1: draw the circuit in Vivado

### 1. Name the project

In Vivado click **New Project**, then **Next** if there is a welcome page. Name: `my_draw4`. Location: `~/fpga`. Click **Next**.

![Name the project](img/01.png)

### 2. Choose the chip

Click **Next** on the type page. Search for `xc7z007sclg400-1`, click it, then **Next** and **Finish**.

![Choose the chip](img/02.png)

### 3. Add the pin file

Click **Add Sources**, choose **constraints**, and add `~/fpga/draw4/pins.xdc`. Click **Finish**.

![Add the pin file](img/03.png)

### 4. Start a drawing

Click **Create Block Design**. Name it `system`. Click **OK**.

![Start a drawing](img/04.png)

### 5. Add a counter

Click **+**, type `binary`, and double-click **Binary Counter**.

![Add a counter](img/05.png)

### 6. Add a slice

Click **+** again, type `slice`, and double-click **Inline Slice**. It picks a few wires out of many.

![Add a slice](img/06.png)

### 7. Set the counter

Double-click the counter. Set **Output Width** to `29` and click **OK**. The clock ticks 100 million times a second, so only the top bits are slow enough to see.

![Set the counter](img/07.png)

### 8. Set the slice

Double-click the slice. Din Width `29`, Din From `28`, Din Down To `25`. That is the top four bits, one for each LED. Click **OK**.

![Set the slice](img/08.png)

### 9. Draw the wire

Drag from **Q** on the counter to **Din** on the slice. The pointer turns into a pencil over a pin.

![Draw the wire](img/09.png)

### 10. Connect the clock to the outside

Right-click the **CLK** pin and choose **Make External**. Do the same for **Dout** on the slice.

![Connect the clock to the outside](img/10.png)

### 11. Rename the two ports

Click the port, then type its new name in **Name** and press Enter. The clock port is `clk` and the LED port is `led`. They must match the names in `pins.xdc`.

![Rename the two ports](img/11.png)

### 12. Check the drawing

Press **F6**. It should say **Validation successful**. Click **OK** and save with Ctrl+S.

![Check the drawing](img/12.png)

### 13. Make the wrapper

Open the **Sources** tab, right-click **system**, choose **Create HDL Wrapper**, then **OK**.

![Make the wrapper](img/13.png)

### 14. Build it

Click **Generate Bitstream**, then **Yes**, then **OK** in the next box. It takes about 2 minutes.

![Build it](img/14.png)

## Part 2: quick test

### 15. Open Hardware Manager

Choose **Open Hardware Manager** and click **OK**.

![Open Hardware Manager](img/15.png)

### 16. Connect to the board

**Board first:** turn it off, put jumper **JP2 on JTAG**, turn it on, and keep USB connected. Click **Open target**, then **Auto Connect**.

![Connect to the board](img/16.png)

### 17. Quick test

Click **Program device**. The bitstream file is normally filled in for you: `my_draw4.runs/impl_1/system_wrapper.bit` inside your project. Click **Program**. The LEDs start now. This is temporary: it is gone when the board turns off.

![Quick test](img/17.png)

## Part 3: store it in internal memory (flash)

### How a program gets into internal memory

Your chip forgets its circuit when the power goes off, and it cannot load one from flash by itself. At power-on the processor runs a small **bootloader** that does the loading. So you pack these into one file, in this order: 1. the bootloader (`fsbl.elf`), 2. your circuit (`.bit`). Then you write that one file, `BOOT.bin`, to the flash. You need the bootloader **even though this project has no C code**.

### 18. Open Create Boot Image

Open **Vitis** with the workspace `~/fpga/guide_demo/vitis_ws`. Use the menu **Vitis > Create Boot Image > Zynq**.

![Open Create Boot Image](img/18.png)

### 19. Add the bootloader

Click the small **+** above the list. Type `~/fpga/starter_files/fsbl.elf`. Type stays **bootloader**. Click **OK**.

![Add the bootloader](img/19.png)

### 20. Add your circuit

Click **+** again. Type `~/fpga/draw4/draw4.bit`. Type is **datafile**. Click **OK**.

### 21. Create the image

The list must show the bootloader **first**, then the circuit. Type `~/fpga/draw4/boot.bif` and `~/fpga/draw4/BOOT.bin`, then click **Create Image**.

![Create the image](img/21.png)

### 22. Open Program Flash

**Board first:** turn it off, put jumper **JP2 on JTAG**, turn it on, and keep USB connected. Then use the menu **Vitis > Program Flash...**

![Open Program Flash](img/22.png)

### 23. Write it to internal memory

Image File: `~/fpga/draw4/BOOT.bin`. **Check this every time:** the form can remember the last project. Offset: `0`. Tick **Verify after flash**. Click **Program**. This replaces what is in flash now. If **Program** stays grey and it says "Flash type is not specified", open the **Flash Type** list and pick `qspi-x4-single` again.

![Write it to internal memory](img/23.png)

### 24. Wait for "Flash Operation Successful"

It takes about a minute.

![Wait for "Flash Operation Successful"](img/24.png)

### 25. Start it from internal memory

Turn the board off. Move **JP2 to QSPI** (the middle). Turn it on. Your program starts by itself, with no computer needed. To load something new later, put JP2 back on JTAG.

## Good to know

- **Using your own project:** the `.bit` file is in `my_draw4/my_draw4.runs/impl_1/system_wrapper.bit`. Type that path when you add your circuit.
- **"A debug session is running":** stop the last Run first (bug icon, red square).
- **Program Flash fails:** check JP2 is on JTAG, and that you turned the board off and on after moving it.
- **Nothing after power-on:** check JP2 is on QSPI, then turn the board off and on.
- **Vivado says "valid license was not found":** you are on a new Wi-Fi network. See `HANDOFF.md`.

## Why it is done this way

- **Why draw.** Verilog and a drawing give the same hardware. A drawing is easier
  when you connect ready-made blocks, and Verilog is easier when you invent something.

## Read more (official)

- RealDigital: [IP Integrator](https://www.realdigital.org/doc/5d91d176541c7ce2639afe249e6783ea)

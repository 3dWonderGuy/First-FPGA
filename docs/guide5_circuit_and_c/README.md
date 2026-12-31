# Guide 5: five LEDs, circuit and C code together

Your Verilog circuit moves a light across LD0 to LD4. Your C program tells it how fast: slow for 4 seconds, then fast for 4 seconds.

Red boxes show what to click or check.

## Before you start

- Files: `~/fpga/combo5` (`chase5.v`, `pins5.xdc`, `main.c`).
- This starts from `blink_gui`, the project from the first, 45-step guide.
- The finished example is `~/fpga/combo5_gui`. Use another name, such as `my_combo5`, for your own.
- **How they talk:** C writes a number to an AXI GPIO block. Its wires go to `step` in your circuit.

## Part 1: the circuit in Vivado

### 1. Copy the old project

Open `blink_gui`, then use **File > Project > Save As**. This saves you from setting up the processor again.

![Copy the old project](img/01.png)

### 2. Give it a name

Name: `my_combo5`. Untick **Include run results**. Click **OK**.

![Give it a name](img/02.png)

### 3. Add your circuit file

Click **Add Sources**. Choose **design sources**. Check this, because Vivado remembers your last choice. Click **Next** and **Add Files**.

![Add your circuit file](img/03.png)

### 4. Pick chase5.v

Add `~/fpga/combo5/chase5.v` and click **Finish**.

![Pick chase5.v](img/04.png)

### 5. Add the pins

Click **Add Sources**, choose **constraints**, **Next**, then **+** and **Add Files**. Pick `~/fpga/combo5/pins5.xdc` and click **Finish**. Keep the old `pins.xdc`: it connects LD0.

![Add the pins](img/05.png)

### 6. Open the drawing and remove the old LED wire

Click **Open Block Design**. Double-click the **Diagram** tab to make it bigger. Click the **led** port on the right and press **Delete**.

![Open the drawing and remove the old LED wire](img/06.png)

### 7. Widen the GPIO

Double-click the middle of the **AXI GPIO** block. Set **GPIO Width** to `32` and click **OK**. Now C can send a big number through it.

![Widen the GPIO](img/07.png)

### 8. Add your own circuit as a block

Right-click an empty spot and choose **Add Module**.

![Add your own circuit as a block](img/08.png)

### 9. Choose chase5

Click **chase5**, then **OK**.

![Choose chase5](img/09.png)

### 10. Wire the clock

Drag from **clk** on chase5 to **FCLK_CLK0** on the processor block.

![Wire the clock](img/10.png)

### 11. Wire the speed

Click the small **+** next to GPIO to open it. Drag from **step** on chase5 to **gpio_io_o** on the GPIO. **This wire is where C meets your circuit.**

![Wire the speed](img/11.png)

### 12. Take the LEDs outside

Click **led** on chase5 and press **Ctrl+T**. Click the new port, and change its **Name** to `led`.

![Take the LEDs outside](img/12.png)

### 13. Check the drawing

Press **F6**. It should say **Validation successful**. Click **OK** and save with Ctrl+S.

![Check the drawing](img/13.png)

### 14. Build it

Click **Generate Bitstream**, then **Yes**. Set **Number of jobs** to `4` so the laptop does not run out of memory. Click **OK**. It takes about 3 minutes.

![Build it](img/14.png)

### 15. Export it for Vitis

Use **File > Export > Export Hardware**.

![Export it for Vitis](img/15.png)

### 16. Include the bitstream

Choose **Include bitstream**. Without it, Vitis gets no circuit. Click **Next**.

![Include the bitstream](img/16.png)

### 17. Name the file

Name: `combo5`. Folder: `~/fpga/combo5`. Click **Next**, then **Finish**.

![Name the file](img/17.png)

## Part 2: the C program in Vitis

### 18. Make a platform

Open Vitis with the workspace `~/fpga/guide_demo/vitis_ws`. Use **File > New Component > Platform**. A platform tells Vitis about your circuit.

![Make a platform](img/18.png)

### 19. Name the platform

For your own, use a new name such as `my_combo5_platform`. Click **Next**.

![Name the platform](img/19.png)

### 20. Pick the exported file

Click **Browse** and pick `~/fpga/combo5/combo5.xsa`. Click **Next**, **Next**, then **Finish**.

![Pick the exported file](img/20.png)

### 21. Send messages to USB

Open **standalone_ps7_cortexa9_0 > Board Support Package > standalone**. Set **stdin** and **stdout** to `ps7_uart_1`. With the wrong port, the program gets stuck at its first message. Then click **Build**.

![Send messages to USB](img/21.png)

### 22. Make the application

Use **File > New Component > Application**. For your own, use a new name such as `my_combo5_app`. Click **Next**.

![Make the application](img/22.png)

### 23. Choose the right platform

Pick your **new** platform, not the old one. Click **Next**, then **Next** again.

![Choose the right platform](img/23.png)

### 24. Add main.c

Click the page icon with a **+** and pick `~/fpga/combo5/main.c`. Click **Next**, then **Finish**.

![Add main.c](img/24.png)

### 25. Build and Run

Check that Component is your app. Click **Build** and wait for the green check. With JP2 on JTAG and the board on, click **Run**. To change the speeds, change `SLOW` and `FAST` in `main.c`: you do not need Vivado for that.

![Build and Run](img/25.png)

### 26. Stop the test

Click the **bug icon**, then the **red square**, then the house icon to go back.

![Stop the test](img/26.png)

## Part 3: store it in internal memory (flash)

### How a program gets into internal memory

Your chip forgets its circuit when the power goes off, and it cannot load one from flash by itself. At power-on the processor runs a small **bootloader** that does the loading. So you pack these into one file, in this order: 1. the bootloader (`fsbl.elf`), 2. your circuit (`.bit`), 3. your program (`.elf`). Then you write that one file, `BOOT.bin`, to the flash.

### 27. Create the boot image

Click **Create Boot Image** in FLOW. After a few seconds the three parts fill in by themselves. Type `~/fpga/combo5/boot.bif` and `~/fpga/combo5/BOOT.bin`, then click **Create Image**.

![Create the boot image](img/27.png)

### 28. Open Program Flash

**Board first:** turn it off, put jumper **JP2 on JTAG**, turn it on, and keep USB connected. Then use the menu **Vitis > Program Flash...**

![Open Program Flash](img/28.png)

### 29. Write it to internal memory

Image File: `~/fpga/combo5/BOOT.bin`. **Check this every time:** the form can remember the last project. Offset: `0`. Tick **Verify after flash**. Click **Program**. This replaces what is in flash now. If **Program** stays grey and it says "Flash type is not specified", open the **Flash Type** list and pick `qspi-x4-single` again.

![Write it to internal memory](img/29.png)

### 30. Wait for "Flash Operation Successful"

It takes about a minute.

![Wait for "Flash Operation Successful"](img/30.png)

### 31. Start it from internal memory

Turn the board off. Move **JP2 to QSPI** (the middle). Turn it on. Your program starts by itself, with no computer needed. To load something new later, put JP2 back on JTAG.

## Good to know

- **"A debug session is running":** stop the last Run first (bug icon, red square).
- **Program Flash fails:** check JP2 is on JTAG, and that you turned the board off and on after moving it.
- **Nothing after power-on:** check JP2 is on QSPI, then turn the board off and on.
- **Vivado says "valid license was not found":** you are on a new Wi-Fi network. See `HANDOFF.md`.

## Why it is done this way

- **Why split the work.** The circuit keeps perfect time but is slow to change. C is
  quick to change but can be interrupted. Each does what it is good at.

## Read more (official)

- RealDigital: [Preparing hardware for ZYNQ](https://www.realdigital.org/doc/bb16275c20b8e11242bf729bba1439a3)
- RealDigital: [Combined ARM and FPGA projects](https://www.realdigital.org/doc/bbb1271b5a05c6370d7c3849f61faf95)

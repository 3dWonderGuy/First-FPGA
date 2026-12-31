# Blink an LED from C code, using the Vivado and Vitis windows

Every picture is from Vivado/Vitis 2026.1, making this project for the RealDigital Blackboard rev D. Red boxes show what to click or check.

## Before you start

- Plug in the T7 drive (Vivado lives on it) and the board, and turn the board on.
- Stay on one Wi-Fi network. If the network changes, the license can stop matching and Vivado closes. The fix is in `HANDOFF.md`.
- Starter files are in `~/fpga/starter_files`: `main.c`, `pins.xdc` and the Blackboard settings. Copies are in this repo (`blink_c/` and `presets/`).

## Part 1: Vivado (make the circuit)

### 1. Start the project

On the Vivado start page click **New Project**, then Next if a welcome page shows. Name it `blink_gui`. Pick a folder you will remember (the picture uses the demo folder; use `~/fpga`). Click **Next**.

![Start the project](img/01.png)

### 2. Project type

Keep **RTL Project** and tick **Do not specify sources at this time**. Next.

![Project type](img/02.png)

### 3. Choose your chip

Type `xc7z007sclg400-1` in the search box and click the one result. Next, then **Finish**.

![Choose your chip](img/03.png)

### 4. Start a drawing

On the left, click **Create Block Design**.

![Start a drawing](img/04.png)

### 5. Name the drawing

Name it `system`. OK.

![Name the drawing](img/05.png)

### 6. Add a block

Click the **+** button above the empty drawing.

![Add a block](img/06.png)

### 7. Add the processor

Type `zynq7` and press Enter on **ZYNQ7 Processing System**.

![Add the processor](img/07.png)

### 8. Open its settings

Double-click the middle of the ZYNQ block.

![Open its settings](img/08.png)

### 9. Load the Blackboard settings

At the top click **Presets**, then **Apply Configuration...**

![Load the Blackboard settings](img/09.png)

### 10. Pick the settings file

Paste this in File name, then click **Open**: `~/fpga/starter_files/BlackBoard_revD_ps_presets.tcl`

![Pick the settings file](img/10.png)

### 11. Check the link to the circuit

Click **PS-PL Configuration**, open **AXI Non Secure Enablement**, then **GP Master AXI Interface**. **M AXI GP0** should already be ticked. Click **OK**.

![Check the link to the circuit](img/11.png)

### 12. Connect memory and fixed pins

Click the blue link **Run Block Automation**.

![Connect memory and fixed pins](img/12.png)

### 13. Accept

Leave everything as it is. **OK**.

![Accept](img/13.png)

### 14. Add the LED block

Click **+** again, type `axi gpio`, press Enter.

![Add the LED block](img/14.png)

### 15. Open its settings

Double-click an empty part of the AXI GPIO block. If a small window about one pin opens, cancel it and try again away from the labels.

![Open its settings](img/15.png)

### 16. One output

Tick **All Outputs** and set **GPIO Width** to `1`. OK.

![One output](img/16.png)

### 17. Wire it to the processor

Click **Run Connection Automation**. Tick only **S_AXI**. OK. Vivado adds two helper blocks by itself.

![Wire it to the processor](img/17.png)

### 18. Find the LED wire

Click the small **+** beside GPIO on the AXI GPIO block. `gpio_io_o` appears: this is the LED wire.

![Find the LED wire](img/18.png)

### 19. Bring it out of the chip

Right-click `gpio_io_o` and choose **Make External**.

![Bring it out of the chip](img/19.png)

### 20. Rename it

Click the new port on the right of the drawing. In the panel on the left change its **Name** to `led` and press Enter. The name must be exactly `led`, because the pin file uses it.

![Rename it](img/20.png)

### 21. Check the drawing

Press **F6**. You want "Validation successful". OK, then click the save (disk) icon.

![Check the drawing](img/21.png)

### 22. Make the wrapper

Open the **Sources** tab, open Design Sources, right-click `system` and choose **Create HDL Wrapper...**

![Make the wrapper](img/22.png)

### 23. Accept

Keep **Let Vivado manage wrapper**. OK.

![Accept](img/23.png)

### 24. Add the LED pin file

On the left click **Add Sources**. Choose **Add or create constraints**. Next.

![Add the LED pin file](img/24.png)

### 25. Add Files

Click **Add Files**.

![Add Files](img/25.png)

### 26. Pick the pin file

Paste `~/fpga/starter_files/pins.xdc`, then **Open**.

![Pick the pin file](img/26.png)

### 27. Finish

Tick **Copy constraints files into project**. **Finish**.

![Finish](img/27.png)

### 28. Build the circuit

Click **Generate Bitstream** on the left, then **Yes**.

![Build the circuit](img/28.png)

### 29. Start it

If the laptop is short of memory, lower **Number of jobs** (2 is gentle). OK. It took about 3 minutes here with 11 jobs.

![Start it](img/29.png)

### 30. Done

When this message shows, click **Cancel**. The circuit is finished.

![Done](img/30.png)

### 31. Export it for Vitis

**File > Export > Export Hardware...**

![Export it for Vitis](img/31.png)

### 32. Include the bitstream

Choose **Include bitstream/binary**. This is easy to miss, and without it Vitis has no circuit to load. Next.

![Include the bitstream](img/32.png)

### 33. Where it goes

Note this folder: `system_wrapper.xsa` is saved here. Next, **Finish**. You can close Vivado.

![Where it goes](img/33.png)

## Part 2: Vitis (write and load the C program)

### 34. Start a platform

Open Vitis with an empty folder as the workspace. On the Welcome page click **New Platform Component**. Keep the name. Next.

![Start a platform](img/34.png)

### 35. Pick your circuit

Click **Browse** and choose the `system_wrapper.xsa` you exported. Next.

![Pick your circuit](img/35.png)

### 36. Processor

Keep `standalone` and `ps7_cortexa9_0`. Next, **Finish**, and wait a little.

![Processor](img/36.png)

### 37. Send messages to the USB port

Open **standalone_ps7_cortexa9_0 > Board Support Package > standalone**. Change **standalone_stdin** and **standalone_stdout** to `ps7_uart_1`. Do not skip this: with `ps7_uart_0` the program got stuck.

![Send messages to the USB port](img/37.png)

### 38. Build the platform

In FLOW at the bottom left click **Build** and wait for the green check.

![Build the platform](img/38.png)

### 39. Start the program

On the Welcome tab click **New Application Component**.

![Start the program](img/39.png)

### 40. Name it

Name it `blink_app`. Next.

![Name it](img/40.png)

### 41. Choose the platform

Click the row **platform**. Next, then Next again on the Domain page.

![Choose the platform](img/41.png)

### 42. Add the C file

Click the page icon with the +, choose `~/fpga/starter_files/main.c`. Next, **Finish**.

![Add the C file](img/42.png)

### 43. Look at the code

Double-click `main.c`. The red underlines are normal. To change the blinking, edit the `usleep` numbers (millionths of a second) and save.

![Look at the code](img/43.png)

### 44. Build the program

Click **Build**. The first time, Vitis asks this. Keep **Always build platform** and click **Save in Workspace Preference**.

![Build the program](img/44.png)

### 45. Run it on the board

Build has a green check. With the board on and the USB cable in, click **Run**. LD0 should do two quick flashes, then pause.

![Run it on the board](img/45.png)

## If something goes wrong

- **"Valid license was not found", or Vivado closes by itself:** the Wi-Fi network changed. See `HANDOFF.md`.
- **Run finds no board:** check the board is on and the USB cable is in.
- **No messages or no blinking:** check step 37, both settings must be `ps7_uart_1`, then Build the platform and the app again.

## Good to know

- **Run** is temporary. Turning the board off removes it, and the board then starts whatever is in its flash.
- To keep it, the program has to be written to flash. `blink_c/README.md` has the commands. Vitis also has **Create Boot Image** under Run; that way has not been tried yet.

## Read more (official)

- RealDigital: [Preparing hardware for ZYNQ](https://www.realdigital.org/doc/bb16275c20b8e11242bf729bba1439a3)
- RealDigital: [Combined ARM and FPGA projects](https://www.realdigital.org/doc/bbb1271b5a05c6370d7c3849f61faf95)
- RealDigital: [Creating a new Vitis project](https://www.realdigital.org/doc/1ea17599778722bbec279c5d2a61e9a8)

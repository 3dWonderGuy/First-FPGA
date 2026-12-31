# Build Flappy Bird yourself, 2: the wiring

**You will make:** the connection between the picture and the processor, drawn by hand in Vivado.

**You will learn:** how to put your own Verilog into a block design, what each block there is for, and how a program can change something inside a circuit.

This is part 2. [Part 1](02a_picture.md) made the picture, [part 3](02c_game.md) makes the game.

!!! note "Test status"
    Drawn by hand and built with exactly these steps (2026-12-30). The `.bit` file is the same as that of the finished game, except for the build time written in it.
    The finished game works on a rev D board with a monitor.

**You need:** the starter project from the C part. No monitor yet.

## The problem

In part 1, your switches told the picture where the bird is. Now a program shall do that. But the program runs in the processor, and the picture is in the FPGA. They are two different things that sit in the same chip.

A C program can do only one thing to the outside world: **write a number to an address**. So we need something with an address on one side and plain wires on the other. This is the **AXI GPIO** block. You have used it since C1, for the LEDs.

```mermaid
flowchart LR
    C["C: Xil_Out32(address, number)"] --> P[Processor]
    P --> X["AXI: which block has this address?"]
    X --> G["gpio_flappy: 32 wires"]
    G -- order --> F[flappy_picture]
    F -- answer --> G
    F --> H[HDMI pins]
```

Compare it with a post office. The number is the letter, the address says which house, AXI is the postman, and GPIO is the letter box in the wall: the postman puts something in from the street, and you see it from inside.

## The letters: how one wire bundle does everything

We need the bird, three pipes, the ground, and 300 places for text. The bundle has only 32 wires. So we send **one thing after another**, and each letter says at its start what it is about:

```text
 bits 31..28     27 ............................. 0
 +-----------+   +--------------------------------+
 | what?     |   | the value                      |
 +-----------+   +--------------------------------+
```

| What | Value |
|---|---|
| 0: bird | 8 to 0: height. 10 to 9: which wing |
| 1, 2, 3: a pipe | 9 to 0: left side + 72. 18 to 10: where the gap begins. 26 to 19: how high it is |
| 4: ground | 4 to 0: how far it has moved. 8: night |
| 5: text | 8 to 0: place. 21 to 16: which letter |

**Two examples, by hand:**

- "The bird is at 200": what = 0, value = 200. As a hex number: `0x000000C8`.
- "Pipe 1 is at x = 300, its gap begins at 150 and is 130 high": `1 << 28 | 130 << 19 | 150 << 10 | 372` = `0x14125974`. The 372 is 300 + 72.

`<<` moves a number to the left into its place, and `|` puts the pieces together. In C you write exactly this line.

## The circuit that opens the letters

```verilog
--8<-- "examples/vc2_flappy/flappy_picture.v"
```

It looks long, but there are only five parts:

**1. The mailbox.**

```verilog
o <= order;
if (o[31:28] < 5)  box[o[30:28]] <= o[26:0];
if (o[31:28] == 5) text[o[8:0]] <= o[21:16];
```

`box` is five registers with 27 bits. The top bits of the letter choose which one takes the value. All others keep theirs. So after sending five letters, all five boxes are full, although they came through the same wires.

Nobody says "a new letter is here". This circuit reads the wires at **every** tick, 100 million times a second. If the same letter is still there, it writes the same number into the same box again. That does no harm, and it saves a signal.

`text` is a small memory with one place for each letter on the screen: 20 in a row and 15 rows.

**2. The screen** from part 1, plugged in as before.

**3. The copy.** `now` takes over all boxes at `y == 524`. That is in the pause after a picture, when nothing is drawn. Why not use `box` directly? The program sends pipe 1, then pipe 2, then pipe 3. If the picture were drawn in the middle of that, one half would be old and the other half new. So the painter only ever sees a complete set.

**4. The answer.** The other 32 wires go back to the program:

- Bits 15 to 0 count the pictures. The program waits until this number changes, and so it runs in step with the monitor, 60 times a second.
- Bits 31 to 16 are always `F1AB`. That is a **name tag**. The program reads it first, and can say "wrong circuit" instead of just not working. This costs nothing and saves hours.

**5. The text.** Each letter fills 32 x 32 dots on the screen. So `x[9:5]` (x divided by 32) is the column, `y[8:5]` is the row, and `row * 20 + column` is the place in the memory. What is left, `x[4:2]` and `y[4:2]`, says which dot inside the letter it is, and `font` answers. The shadow is the same question asked again for a dot 4 to the left and 4 up.

## Draw it

Now to the window. We begin with a copy, so that your starter project stays as it is.

### 1. Copy the starter project

Open your starter project. **File > Project > Save As**, name `my_flappy`, click **OK**.

### 2. Add the files

**Add Sources > Add or create design sources**, and add these seven files from `~/fpga/vc2_flappy`: `flappy_picture.v`, `flappy_paint.v`, `bird.v`, `font.v`, `screen.v`, `tmds_encode.v`, `tmds_send.v`.

Then **Add Sources > Add or create constraints**, and add `pins_hdmi.xdc`. It says to which pins the HDMI wires go.

**Why is nothing happening yet?** The files are in the project, but nobody uses them. A Verilog module is only a plan. It becomes hardware when something contains it.

### 3. Open the drawing

Click **Open Block Design** on the left. You see the starter circuit:

| Block | What it does |
|---|---|
| `ps` (ZYNQ) | The processor. In the FPGA it is only a block with wires |
| `ps_axi_periph` | The postman (AXI Interconnect): looks at the address and sends the number to the right block |
| `rst_ps_100M` | Makes a clean reset signal for all blocks |
| `gpio_led`, `gpio_in` ... | The letter boxes, one for each group of parts |
| `rgb_pwm`, `seven_seg` ... with RTL on them | Verilog modules, like the one you add now |

If it is too small, click the box symbol at the top right of the Diagram window to make it large.

### 4. Put your module into the drawing

Right-click an empty place and choose **Add Module...**. Choose **flappy_picture** and click **OK**.

![Add Module](img/vc2_w_module.png)

**Why only this one and not all seven?** `flappy_picture` contains the others. You only place the outermost box.

Vivado shows two warnings: `FREQ_HZ bus parameter is missing` for `hdmi_clk_p` and `hdmi_clk_n`. Because of the names, Vivado thinks these are clocks for other blocks, and wants to know how fast. They only go to the monitor, so click **OK**.

### 5. Add the letter box

Click **+** at the top, type `axi gpio`, and press Enter.

![Add an AXI GPIO](img/vc2_w_ip.png)

### 6. Set it

Double-click the new block and set:

- **All Outputs** for the first channel: 32 wires **from** the program.
- **Enable Dual Channel**: a second bundle.
- **All Inputs** under GPIO 2: 32 wires **to** the program.

![The settings](img/vc2_w_gpio.png)

**Out and in are seen from the processor.** An order leaves the processor, so it is an output of this block, and an input of `flappy_picture`. This confuses everybody at first.

### 7. Give it its name

Click the block once. In **Block Properties**, change the name to `gpio_flappy` and press Enter.

![The name](img/vc2_w_name.png)

**This is not only for beauty.** Vitis makes a name for the C program from it: `gpio_flappy` becomes `XPAR_GPIO_FLAPPY_BASEADDR`. With another name here, `main.c` does not compile.

### 8. Let Vivado draw the boring wires

Click **Run Connection Automation** in the blue line at the top. Tick **only** these two:

- `flappy_picture_0` > **clk**
- `gpio_flappy` > **S_AXI**

![Connection Automation](img/vc2_w_auto.png)

- **S_AXI** is the street side of the letter box. AXI is many wires, and it needs a clock, a reset and a free place on the postman. Vivado does all of this for you.
- **clk** gets `FCLK_CLK0`, the 100 MHz clock that comes from the processor block.
- **Do not tick GPIO and GPIO2.** Then Vivado would connect them to parts of the board, but they shall go to your module.

### 9. Draw the two wires that matter

1. Click **Regenerate Layout** (the round arrow) to tidy up.
2. Click the small **+** next to **GPIO** and **GPIO2** on `gpio_flappy`. The bundles open, and you see the real wires inside.
3. Move the mouse to **gpio_io_o** until it becomes a pencil. Drag to **order** on `flappy_picture_0`.
4. In the same way, drag from **answer** to **gpio2_io_i**.

![The two wires](img/vc2_w_wires.png)

The blue one is `answer`, the way back. The end `_o` means out, `_i` means in.

### 10. Lead HDMI out of the chip

Right-click the pin **hdmi_clk_p** and choose **Make External**. Do the same with `hdmi_clk_n`, `hdmi_d_p` and `hdmi_d_n`. Or click the pin and press **Ctrl+T**.

![Make External](img/vc2_w_external.png)

### 11. Repair the names

Look at the new ports: Vivado has added `_0` to each name.

![Names with _0](img/vc2_w_ports.png)

The pin file talks about `hdmi_clk_p`, and that port does not exist now. So click each port and take away the `_0` in **External Port Properties**.

![Without _0](img/vc2_w_rename.png)

This is the end result:

![All four names are right](img/vc2_w_done.png)

!!! warning "The mistake that costs the most time"
    With a wrong name, Vivado stops only at the very end, after several minutes, with `Unspecified I/O Standard` (NSTD-1) or `Unconstrained Logical Port` (UCIO-1). If you see that, compare the port names with the `.xdc` file, letter by letter.

### 12. Look at the address

Click the tab **Address Editor**.

![The addresses](img/vc2_w_addr.png)

`gpio_flappy` has got `0x4125_0000`. This is the house number. The program writes orders to it, and reads the answer 8 bytes further, at `0x4125_0008`: this is where the second channel of every AXI GPIO is.

### 13. Check and build

1. Go back to **Diagram** and press **F6**. It should say **Validation successful**.
2. **Ctrl+S** to save.
3. **Generate Bitstream**, then **Yes** and **OK**. It took about three minutes here. The WNS is 2.2 ns, so there is enough time.
4. **File > Export > Export Hardware**, choose **Include bitstream**. You get an `.xsa` file for Vitis.

**What is in the `.xsa`?** The circuit, and a list of all blocks with their names and addresses. That is how Vitis can know `XPAR_GPIO_FLAPPY_BASEADDR`. If you change something in the drawing, you must export again.

## And what does `add_flappy.tcl` do?

Exactly what you just did. Each click in Vivado is also a command. If you compare them, you can read any Tcl script:

| Your click | The command in the script |
|---|---|
| Add Sources | `add_files` |
| Add Module | `create_bd_cell -type module -reference flappy_picture` |
| + and AXI GPIO | `create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio` |
| The settings | `set_property -dict {CONFIG...}` |
| Run Connection Automation | `apply_bd_automation` |
| Drag a wire | `connect_bd_net` |
| Make External | `create_bd_port` and `connect_bd_net` |
| F6 | `validate_bd_design` |

By the way, the **Tcl Console** shows the command for everything you click. This is the best way to learn them, and it is how such scripts are made.

## If something goes wrong

| What you see | Fix |
|---|---|
| `flappy_picture` is not in the list of Add Module | The files are missing, or one has a red mark in **Sources** |
| No pencil on a pin | Zoom in. The mouse must be on the short line outside the block |
| `XPAR_GPIO_FLAPPY_BASEADDR` undeclared | The block has another name, or you did not export again |
| Yellow line "critical warnings" with `FREQ_HZ` | All right, see step 4 |

## Read more (official)

- RealDigital: [IP Integrator](https://www.realdigital.org/doc/5d91d176541c7ce2639afe249e6783ea), about drawings with blocks
- RealDigital: [GPIO](https://www.realdigital.org/doc/25bc9b4ca6fbcb20e44a0ae17631943a)

**Next:** [Part 3: The game](02c_game.md)

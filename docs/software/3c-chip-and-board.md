# Part III c: The chip and the board

After a build you can open the finished design and look into it. The pictures show the clock from [D3](../drawing/03_clock.md).

## Open the finished design

Click **Open Implemented Design**.

![The chip](img/t_chip.png)

The black picture is the chip. The small light-blue spot is the **whole clock**: five counters, the gates and the display. The coloured frames `X0Y0` to `X1Y1` are the four clock regions: parts of the chip that share clock wires.

| Button in the chip view | Does |
|---|---|
| **Zoom Fit**, **Select Area** | As in the drawing |
| **Auto-fit Selection** | Click a part in **Netlist**, and the view goes there. Switch this on first |
| **Routing Resources** | Shows the real wires |
| **Show Cell Connections** | Lines from the part you clicked to its neighbours |
| **Pblock** buttons, **Cell Drag & Drop** | Place parts by hand. Leave them alone: Vivado does this better |

## The reports

![The list of reports](img/t_reports.png)

| Report | Question | Look at it |
|---|---|---|
| **Report Timing Summary** | Is it fast enough? | After every build |
| **Report Utilization** | How full is the chip? | When it does not fit, or out of interest |
| **Report Power** | How much power? | With a battery |
| **Report DRC** | Does it break a rule of the chip? | When the bitstream fails |
| **Report Methodology** | Did I do something unwise? | Read it once |
| **Report Clock Networks** | Which clocks are there? | When a clock is missing |
| **Report Clock Interaction** | Do signals go from one clock to another? | With two clocks, as in [VC2](../together/02_flappy.md) |
| **Report Noise** | Do the pins disturb each other? | Never, for these projects |
| **Schematic** | The parts as a drawing | To understand a path |

**DRC** means *design rule check*. "Rule" is meant hard: a broken one can stop the build. **Methodology** is only good advice.

## Follow the slowest path

This is the best exercise on this page. It shows what WNS really is.

1. In the tab **Timing**, click the blue number next to **Worst Negative Slack**.

    ![The slowest paths](img/t_paths.png)

2. Read the first row:

    | Column | Here | Means |
    |---|---|---|
    | **Requirement** | 10.0 | One tick at 100 MHz |
    | **Total Delay** | 4.899 | So long is the signal under way |
    | **Logic Delay** | 2.355 | Of this, in the parts |
    | **Net Delay** | 2.544 | Of this, **in the wires** |
    | **Levels** | 8 | Through so many parts, one after another |
    | **Slack** | 5.069 | Time left |

3. Click the row and press **F4**:

    ![The slowest path as a drawing](img/t_path.png)

**What does it tell you?** The names of the boxes show it: this is inside `one_second`, the counter with 27 bits. That makes sense. To add 1 to 99,999, the carry must run through all the digits, just like on paper. The longest counter is the slowest part.

**And half of the time is in the wires.** That is why Vivado places connected parts close together.

*Why is 10 - 4.899 not exactly 5.069?* The clock itself does not arrive everywhere at the same moment, and the flip-flop at the end has its own small timing needs. Vivado includes these corrections.

*Why does it say `<hidden>`?* The counter is a block from AMD, and its inside is locked. In your own Verilog you see your own names.

## The Hardware Manager

Here Vivado talks to the board.

1. Switch the board on, with USB connected.
2. **Open Hardware Manager**, then **Open target > Auto Connect**.

| Line in **Hardware** | What it is |
|---|---|
| `localhost` | A small program on your laptop that talks to the USB cable |
| `xilinx_tcf/...` | The USB chip on your board, with its serial number |
| `arm_dap_0` | The door to the **processor**. Vivado does not use it, but Vitis does |
| `xc7z007s_1` | The door to the **FPGA**. This is where you load |
| `XADC` | The thermometer in the chip |

### Program Device

| Field | Means |
|---|---|
| **Bitstream file** | What is loaded. **Read the name**: after several projects, an old one may stand here |
| **Debug probes file** | Only for measuring inside the chip, as in [V10](../verilog/10_recorder.md). Otherwise empty |

It is gone after power-off. To keep it, see [Keep a program](../store/index.md).

### The menu of the chip: one dangerous line

![The menu of the chip](img/t_chipmenu.png)

!!! danger "Never use Program eFUSE Registers"
    eFUSEs are tiny fuses in the chip that are **burned once and forever**. Companies store secret keys there. A mistake cannot be undone, and the board may never start your programs again.
    The two lines with **BBR Key** are also for secret keys. You do not need them.

| Line | Use |
|---|---|
| **Program Device...** | Load a circuit |
| **Refresh Device** | Ask the board again, after you switched it off and on |
| **Add Configuration Memory Device...** | For the flash. On this board, do it with Vitis: see [Keep a program](../store/index.md) |

### How warm is my chip?

A nice extra that needs no circuit and no program:

1. Connect the board as above.
2. Click **Dashboard** at the top, then **New Dashboard...**
3. Tick **XADC** and click **OK**.

![The temperature of the chip](img/t_temp.png)

This is a real board, with the light show from [D4](../drawing/04_show.md): 45.6 °C. Put a finger on the chip and watch the line. The chip may be up to 85 °C warm inside, so there is no danger.

## Read more (official)

- RealDigital: [Synthesis, implementation and bitstream](https://www.realdigital.org/doc/bd6a53089056fc9e2888deabdfcb2a66)
- AMD: [The Properties window](https://docs.amd.com/r/en-US/ug893-vivado-ide/Using-the-Properties-Window)

Next: [Part IV: Inside the ZYNQ block](4-zynq-block.md)

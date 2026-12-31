# Keep a program after power-off

**Run** is temporary. To keep a program, store it in the board's **flash** or on
an **SD card**. The steps are the same for C, Verilog, drawings and assembly.

## Why it takes more than one file

The chip forgets its circuit when the power goes off, and it cannot load one by
itself. A small **bootloader** has to do it. So you pack these into `BOOT.bin`,
**in this order**:

| Order | File | Needed |
|---|---|---|
| 1 | `fsbl.elf`, the bootloader | Always, even with no C code |
| 2 | `.bit`, the circuit | When you use the FPGA |
| 3 | `.elf`, your program | When you have C or assembly |

## Step 1: Make BOOT.bin

**You have a program (C or assembly):** choose it as the Component, click
**Build**, then **Create Boot Image**. Wait a few seconds for the three files to
appear. Choose where to save `boot.bif` and `BOOT.bin`, then click
**Create Image**.

![Create Boot Image, filled in](img/1.png)

**You have only a circuit:** use **Vitis > Create Boot Image > Zynq** and add
`fsbl.elf` and your `.bit` yourself.
[Guide 3](../guide3_logic/README.md) shows each click.

## Step 2, choice A: Flash

1. Turn the board off, put **JP2 on JTAG**, turn it on, and connect USB.
2. Use **Vitis > Program Flash**.

    ![The Program Flash menu](img/2.png)

3. Fill in the form, then click **Program**.

    ![The Program Flash form, filled in](img/3.png)

    | Box | Value |
    |---|---|
    | Image File | Your `BOOT.bin`. **Check it every time** |
    | Offset | `0` |
    | Flash Type | `qspi-x4-single`. Never *dual*: the board has one flash chip |
    | Init File | An `fsbl.elf` made for this board |
    | Verify after flash | Ticked |

4. Wait about a minute for **Flash Operation Successful**.

    ![The success message](img/4.png)

5. Turn the board off, move **JP2 to QSPI** (the middle), and turn it on.

Flash holds one `BOOT.bin` at a time. A new one replaces the old one.

## Step 2, choice B: SD card

!!! note "Test status"
    Works on a rev D board (2026-12-30) with a 4 GB card, FAT32, and the 5-LED
    program from [Guide 5](../guide5_circuit_and_c/README.md).

1. Use a card formatted as **FAT32**. Many small cards already are, so check before
   you format: formatting erases the card.
2. Copy `BOOT.bin` to the card, not inside a folder. Keep that exact name. Eject the
   card before you pull it out, or the file may be incomplete.
3. Turn the board off and put the card in.
4. Move **JP2 to SD** and turn the board on.

An SD card is handy for switching programs: copy a different `BOOT.bin` and no
flash writing is needed. The program in flash stays there, and JP2 decides which one
starts. That is **why** the jumper exists: a small program built into the chip reads it at
power-on to know where to look for `BOOT.bin`.

## If it does not start

| What you see | Try |
|---|---|
| DONE light stays off | Check JP2. Check that the bootloader is first in the list. Check that the circuit used the rev D settings file |
| DONE is on, but the program does nothing | Set `stdin` and `stdout` to `ps7_uart_1` in the platform, rebuild, and make `BOOT.bin` again |
| Program Flash fails | JP2 must be on JTAG, and the board turned off and on after moving it |
| "Flash type is not specified" | Pick the flash type in the list again |

More: [Fix a problem](../reference/problems.md)

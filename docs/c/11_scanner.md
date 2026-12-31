# C11: Wi-Fi scanner

**You will make:** the board looks for Wi-Fi networks nearby. The display shows how
many it found, and your computer shows their names and strength.

**You will learn:** how two computers on one board talk to each other, and how to
pick useful parts out of a long text.

!!! note "Test status"
    Run on a rev D board on 2026-12-30. Two searches found 17 and 20 networks. The
    module's old mode was back afterwards. BTN0 and the display work too.

## The idea

The wireless module, an **ESP32**, is a complete small computer with its own
processor and software. Your C program does not control the radio. It sends the
module a line of text, such as `AT+CWLAP`, and the module answers with text.

**Why do it this way?** Wi-Fi is very complicated: radio timing, passwords,
encryption. The module's maker already solved it. You only need to know what to ask.
Modems worked like this in the 1980s, and the `AT` (attention) comes from them.

## Make it

You need the platform from [the starter circuit](../starter/README.md). Then use
the same clicks as [C1](01_buttons/README.md), steps 1 to 7:

| Box | Value |
|---|---|
| Name | `my_scanner` |
| Platform | `starter_platform` |
| Source file | `~/fpga/c11_scanner/main.c` |

## What you should see

LD0 is on for about three seconds. Then the list appears in the **/dev/ttyUSB1** tab.
These names are made up:

```text
Searching...
-48 dBm  ####.  HomeNetwork
-76 dBm  ##...  Neighbour
-91 dBm  .....  (hidden name)
3 networks
Press BTN0 to search again
```

The program does not join a network and needs no password.

## The code

```c
--8<-- "examples/c11_scanner/main.c"
```

## Why it works

- **Why signal strength is negative.** It is compared with one milliwatt, and what
  arrives is far weaker. Closer to zero is stronger: -50 is good, -90 barely there.
  Every 10 steps down means ten times less power.
- **Why save the whole answer before printing.** The serial link has a small waiting
  room of 64 letters. Printing takes as long as receiving, so letters would arrive
  while we are busy and be lost. First collect, then work.
- **Why wait for `OK`.** The module needs seconds to search. `OK` or `ERROR` is its
  way of saying "I am finished".
- **Why a time limit.** If the module never answers, a program without a limit
  would hang forever, and you would not know why.
- **Why pin 25 before pin 26.** The module looks at pin 25 only at the moment it wakes.
  High means "run your program". Low means "wait for new software".
- **Why change the mode and put it back.** Our module was set up to be a hotspot,
  and in that mode it does not search. It remembers the mode without power, so a
  polite program leaves it as it was.

If you turn the power off **during** a search, the module may stay in mode 1.
That does no harm, and the scanner still works.

## Talk to it yourself

[`examples/c11_wireless`](https://github.com/3dWonderGuy/First-FPGA/tree/main/examples/c11_wireless)
passes everything you type to the module. Try these. Each line must end with
Enter as **CR and LF**, or the module waits forever:

| Type | Answer |
|---|---|
| `AT` | `OK` |
| `AT+GMR` | Its software version. Ours is from 2018 |
| `AT+CWMODE?` | 1 = joins networks, 2 = is a hotspot, 3 = both |

## Now try this

1. Light more LEDs for a stronger best signal.
2. Search every 30 seconds by itself.
3. Walk around with the board and find where a network is strongest.

## If something goes wrong

| What you see | Fix |
|---|---|
| "The module did not answer" | Run it again. Check that the platform is `starter_platform` |
| The board restarts | The radio may need more power than USB gives. Use the extra power socket |
| The number changes each time | Normal: weak networks come and go |

## Read more (official)

- RealDigital: [UARTs and serial ports](https://www.realdigital.org/doc/7d93df01f5ae9bcb7a0e6859badee09c) and [the UART controller](https://www.realdigital.org/doc/ef3498f424aaa1b20b5199907ba12b4c)
- Espressif: [All AT commands](https://docs.espressif.com/projects/esp-at/en/latest/esp32/AT_Command_Set/index.html) and [the Wi-Fi ones](https://docs.espressif.com/projects/esp-at/en/latest/esp32/AT_Command_Set/Wi-Fi_AT_Commands.html).
  They describe newer software, so some commands will give `ERROR` here.

Next: [C12: Messages from your phone](12_bluetooth.md)

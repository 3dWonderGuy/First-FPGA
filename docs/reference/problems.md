# Fix a problem

These all happened while making this site, unless marked otherwise.

## Vivado

| Message or problem | Cause | Fix |
|---|---|---|
| "A valid license was not found" | The license is tied to your network card's address, and Linux may use a different made-up address on each Wi-Fi network | Set that network to use the card's permanent address, then reconnect |
| Vivado closes by itself with a license error | You changed Wi-Fi network while it was open | Stay on one network |
| My file is not in the project | Add Sources remembers *constraints* or *design* from last time | Check the choice before clicking Next |
| The laptop freezes during a build | Too many jobs for the memory | Set **Number of jobs** to 2 or 4 |

## Vitis

| Message or problem | Cause | Fix |
|---|---|---|
| `undefined reference to 'sqrtf'` or `'atan2f'` | The maths library is not added | App > **Settings > UserConfig.cmake > Libraries**, add `m`. [Why](../c/09_level.md) |
| `xtime_l.h: No such file` | Vitis moved the time functions | Use `#include "xiltimer.h"` |
| Times are 4 times too long | `COUNTS_PER_SECOND` has no brackets inside it | Write `(COUNTS_PER_SECOND)`. [Why](../c/15_logger.md) |
| The temperature is sometimes wrong by one degree | The first reading after a pause can hold old whole degrees | Read twice, use the second. [Why](../c/15_logger.md#a-second-bug-wrong-by-one-degree) |
| "A debug session is running" | The last Run is still active | Bug icon, then red square |
| Build or Run uses the wrong project | Component points to something else | Choose it in **Flow** |
| No messages from the board | Debug Console is in front | Click the **/dev/ttyUSB1** tab |
| Only some messages or keys arrive | Two programs are reading the serial port | Close the other one |
| "The workspace is already in use" | An old copy of Vitis is still running | Close it and wait a moment, then open Vitis again |
| The program stops at its first message | Messages go to `ps7_uart_0`, which is not connected to USB | In the platform, set `stdin` and `stdout` to `ps7_uart_1`, then rebuild |
| My circuit change has no effect | Vitis still has the old `.xsa` | Open the platform, **Switch / re-read XSA**, and build it again |

## Storing and starting

| Message or problem | Cause | Fix |
|---|---|---|
| "Flash type is not specified" | The form lost its value | Pick `qspi-x4-single` again |
| The old program is still there | Image File still points to the last project | Check the path and program again |
| Program Flash fails | JP2 is not on JTAG | Move it, then turn the board off and on |
| DONE stays off after power-on (likely cause, not proven) | The processor block has Vivado's default memory settings: 32-bit, but this board needs 16-bit | Load the [rev D settings file](https://github.com/3dWonderGuy/First-FPGA/tree/main/presets), then rebuild everything |

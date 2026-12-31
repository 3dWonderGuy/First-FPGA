# C cheat sheet

Marked **used** if our projects run it on the board. The rest is not tested here yet.

## Messages: `#include "xil_printf.h"`

| Code | Does | Status |
|---|---|---|
| `xil_printf("Hi\r\n");` | Sends text. End lines with `\r\n` | used |
| `xil_printf("%d\r\n", n);` | Sends a whole number | used |
| `xil_printf("%x\r\n", n);` | Sends a number in hexadecimal | not tested |

`xil_printf` cannot print decimals such as `3.14`.

## Waiting: `#include "sleep.h"`

| Code | Does | Status |
|---|---|---|
| `usleep(1000);` | Waits 1000 microseconds, which is 1 millisecond | used |
| `sleep(2);` | Waits 2 seconds | used |

## Processor pins (MIO): `#include "xgpiops.h"`

For LD8, BTN4 and BTN5. Start with this once:

```c
static XGpioPs pins;
XGpioPs_Config *config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
XGpioPs_CfgInitialize(&pins, config, config->BaseAddr);
```

| Code | Does | Status |
|---|---|---|
| `XGpioPs_SetDirectionPin(&pins, pin, 1);` | `1` output, `0` input | used |
| `XGpioPs_SetOutputEnablePin(&pins, pin, 1);` | Turns an output on. Needed for outputs | used |
| `XGpioPs_WritePin(&pins, pin, 1);` | Sets a pin on or off | used |
| `XGpioPs_ReadPin(&pins, pin)` | Gives `1` or `0` | used |

## Pins through the FPGA (AXI GPIO): `#include "xgpio.h"`

For LD0 to LD9. Your circuit needs an AXI GPIO block.

```c
static XGpio leds;
XGpio_Initialize(&leds, XPAR_XGPIO_0_BASEADDR);
```

| Code | Does | Status |
|---|---|---|
| `XGpio_SetDataDirection(&leds, 1, 0);` | Channel 1, all outputs. **Here `0` is output** | used |
| `XGpio_DiscreteWrite(&leds, 1, value);` | Sets all LEDs at once, one bit each | used |
| `XGpio_DiscreteRead(&leds, 1)` | Reads all pins at once | not tested |

!!! warning "The two are opposite"
    For an output, `XGpioPs` wants `1` and `XGpio` wants `0`.

## Keyboard input: `#include "xuartps_hw.h"`

| Code | Does | Status |
|---|---|---|
| `XUartPs_RecvByte(XPAR_XUARTPS_1_BASEADDR)` | Waits for one key and gives it to you | used |
| `XUartPs_IsReceiveData(XPAR_XUARTPS_1_BASEADDR)` | Has a key arrived? Does not wait | used |

## Measuring time: `#include "xiltimer.h"`

| Code | Does | Status |
|---|---|---|
| `XTime t; XTime_GetTime(&t);` | Reads a counter that never stops | used |
| `COUNTS_PER_SECOND` | How far it counts in one second | used |

## Sensors, timer and flash

These need a few setup lines. Copy them from the project.

| Part | Header | Example |
|---|---|---|
| I2C sensors | `xiicps.h` | [C3](../c/03_temperature.md) |
| Voltages (XADC) | `xadcps.h` | [C4](../c/04_thumbwheel.md) |
| Timer and interrupts | `xscutimer.h`, `xinterrupt_wrap.h` | [C5](../c/05_timer.md) |
| Flash | `xqspips.h` | [C7](../c/07_save.md) |

## Bits: one LED each

| Code | Means |
|---|---|
| `1u << 3` | Only LD3 |
| `(1u << 0) \| (1u << 9)` | LD0 and LD9 |
| `value \|= 1u << 3;` | Turn LD3 on, leave the rest |
| `value &= ~(1u << 3);` | Turn LD3 off, leave the rest |
| `value ^= 1u << 3;` | Flip LD3 |
| `(value >> 3) & 1` | Is bit 3 on? |
| `0x3FF` | All ten LEDs |

// Reaction game. Press BTN4 (or the space bar) to start.
// When all ten LEDs light up, press again as fast as you can.
#include "xgpio.h"
#include "xgpiops.h"
#include "xuartps_hw.h"
#include "xiltimer.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

#define BTN4     50
#define ALL_LEDS 0x3FF
#define KEYBOARD XPAR_XUARTPS_1_BASEADDR

static XGpio leds;
static XGpioPs pins;

// Time since start, in microseconds
static u64 now_us(void)
{
    XTime t;
    XTime_GetTime(&t);
    return (u64)t * 1000 / (COUNTS_PER_SECOND / 1000);
}

// 1 if BTN4 is down or the space bar was typed
static int pressed(void)
{
    if (XUartPs_IsReceiveData(KEYBOARD) && XUartPs_RecvByte(KEYBOARD) == ' ')
        return 1;
    return XGpioPs_ReadPin(&pins, BTN4);
}

static void wait_for_release(void)
{
    while (XGpioPs_ReadPin(&pins, BTN4)) { }
    usleep(20000);                               // ignore contact bounce
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_XGPIO_0_BASEADDR);
    XGpio_SetDataDirection(&leds, 1, 0);
    XGpioPs_Config *config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
    XGpioPs_CfgInitialize(&pins, config, config->BaseAddr);
    XGpioPs_SetDirectionPin(&pins, BTN4, 0);

    u32 best = 0;                                // 0 means no score yet
    while (1) {
        XGpio_DiscreteWrite(&leds, 1, 1);        // LD0: ready
        xil_printf("\r\nPress BTN4 or space to start\r\n");
        while (!pressed()) { }
        u64 start = now_us();                    // your timing makes it random
        wait_for_release();

        XGpio_DiscreteWrite(&leds, 1, 0);
        xil_printf("Wait for the lights...\r\n");
        u64 go = now_us() + 1500000 + start % 3000000;   // 1.5 to 4.5 s

        int too_early = 0;
        while (now_us() < go) {
            if (pressed()) {
                too_early = 1;
                break;
            }
        }
        if (too_early) {
            xil_printf("Too early!\r\n");
            wait_for_release();
            continue;                            // back to the start
        }

        XGpio_DiscreteWrite(&leds, 1, ALL_LEDS);
        u64 lit = now_us();
        while (!pressed()) { }
        u32 ms = (u32)((now_us() - lit) / 1000);
        wait_for_release();

        if (best == 0 || ms < best) best = ms;
        xil_printf("%d ms. Best: %d ms\r\n", ms, best);
    }
}

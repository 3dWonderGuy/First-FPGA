// Blinks LEDs from C code on the Zynq's ARM processor.
// LD0 and LD1 take turns. All ten LEDs (LD0..LD9) are wired up, so you can
// make any pattern by changing only this file.
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// One bit per LED: LD(0) is LD0, LD(9) is LD9.
// Join several with |, for example LD(0) | LD(3).
#define LD(n) (1u << (n))

// ---- Change these to change the blinking ----
#define PATTERN_A  LD(0)
#define PATTERN_B  LD(1)
#define WAIT_US    300000      // microseconds each one stays on (0.3 s)
// ---------------------------------------------

static XGpio leds;

int main(void)
{
    if (XGpio_Initialize(&leds, XPAR_XGPIO_0_BASEADDR) != XST_SUCCESS) {
        xil_printf("GPIO init failed\r\n");
        return 1;
    }
    XGpio_SetDataDirection(&leds, 1, 0);      // 0 = all outputs

    int count = 0;
    while (1) {
        XGpio_DiscreteWrite(&leds, 1, PATTERN_A);
        usleep(WAIT_US);
        XGpio_DiscreteWrite(&leds, 1, PATTERN_B);
        usleep(WAIT_US);
        xil_printf("two leds %d\r\n", ++count);
    }
}

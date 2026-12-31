// Works together with the chase5 circuit. The circuit moves the light by
// itself; this program only tells it how fast to go.
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// ---- Change these to change the speeds ----
#define SLOW   40000000u     // clock ticks per move: 0.40 s at 100 MHz
#define FAST    8000000u     // 0.08 s
#define HOLD_S  4            // seconds at each speed
// -------------------------------------------

static XGpio speed;

int main(void)
{
    if (XGpio_Initialize(&speed, XPAR_XGPIO_0_BASEADDR) != XST_SUCCESS) {
        xil_printf("GPIO init failed\r\n");
        return 1;
    }
    XGpio_SetDataDirection(&speed, 1, 0);     // 0 = all outputs

    while (1) {
        xil_printf("combo5 slow\r\n");
        XGpio_DiscreteWrite(&speed, 1, SLOW);
        sleep(HOLD_S);
        xil_printf("combo5 fast\r\n");
        XGpio_DiscreteWrite(&speed, 1, FAST);
        sleep(HOLD_S);
    }
}

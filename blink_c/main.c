// Blinks LD0 from C code running on the Zynq's ARM processor.
// Pattern: two quick flashes, then a pause (like a heartbeat).
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

#define LED_CHANNEL 1

static XGpio leds;

static void flash_once(void)
{
    XGpio_DiscreteWrite(&leds, LED_CHANNEL, 1);   // LED on
    usleep(100000);                               // wait 0.1 s
    XGpio_DiscreteWrite(&leds, LED_CHANNEL, 0);   // LED off
    usleep(150000);                               // wait 0.15 s
}

int main(void)
{
    if (XGpio_Initialize(&leds, XPAR_XGPIO_0_BASEADDR) != XST_SUCCESS) {
        xil_printf("GPIO init failed\r\n");
        return 1;
    }
    XGpio_SetDataDirection(&leds, LED_CHANNEL, 0); // 0 = output

    int beats = 0;
    while (1) {
        flash_once();
        flash_once();
        usleep(1000000);                           // pause 1 s
        xil_printf("heartbeat %d\r\n", ++beats);
    }
}

// Two things at once: a timer blinks LD0 while main() does slow work.
#include "xscutimer.h"
#include "xinterrupt_wrap.h"
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// The timer counts at half the processor's speed
#define TICKS_PER_SECOND (XPAR_CPU_CORE_CLOCK_FREQ_HZ / 2)
#define BLINKS_PER_SECOND 2

static XScuTimer timer;
static XGpio leds;
static volatile u32 flips = 0;                   // volatile: changed by the interrupt

// The processor jumps here by itself every time the timer reaches zero
static void on_timer(void *unused)
{
    (void)unused;
    XScuTimer_ClearInterruptStatus(&timer);
    flips++;
    XGpio_DiscreteWrite(&leds, 1, flips & 1);    // LD0 on, off, on, off
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_XGPIO_0_BASEADDR);
    XGpio_SetDataDirection(&leds, 1, 0);

    XScuTimer_Config *config = XScuTimer_LookupConfig(XPAR_XSCUTIMER_0_BASEADDR);
    if (config == NULL ||
        XScuTimer_CfgInitialize(&timer, config, config->BaseAddr) != XST_SUCCESS) {
        xil_printf("Timer init failed\r\n");
        return 1;
    }
    XScuTimer_EnableAutoReload(&timer);          // start again after each zero
    XScuTimer_LoadTimer(&timer, TICKS_PER_SECOND / (BLINKS_PER_SECOND * 2) - 1);

    if (XSetupInterruptSystem(&timer, on_timer, config->IntrId,
                              config->IntrParent,
                              XINTERRUPT_DEFAULT_PRIORITY) != XST_SUCCESS) {
        xil_printf("Interrupt setup failed\r\n");
        return 1;
    }
    XScuTimer_EnableInterrupt(&timer);
    XScuTimer_Start(&timer);

    xil_printf("\r\nThe timer blinks LD0. main() is free.\r\n");
    while (1) {
        sleep(3);                                // slow work
        xil_printf("main() woke up. LD0 flipped %d times\r\n", flips);
    }
}

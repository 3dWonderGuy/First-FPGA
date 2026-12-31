// Switches light the LEDs above them. The display counts button presses.
// BTN0 = one more, BTN1 = one less, BTN2 = back to zero.
// Needs the starter circuit.
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// The names come from the block names in the Vivado drawing
#define LEDS_ADDR      XPAR_GPIO_LED_BASEADDR
#define INPUTS_ADDR    XPAR_GPIO_IN_BASEADDR
#define DISPLAY_ADDR   XPAR_GPIO_SEG_BASEADDR

static XGpio leds, inputs, display;

// The display circuit shows hex digits. This packs a normal number so that
// each decimal digit gets its own hex digit: 42 becomes 0x0042.
static u32 to_digits(int n)
{
    u32 out = 0;
    for (int place = 0; place < 4; place++) {
        out |= (u32)(n % 10) << (4 * place);
        n /= 10;
    }
    return out;
}

int main(void)
{
    XGpio_Initialize(&leds, LEDS_ADDR);
    XGpio_Initialize(&inputs, INPUTS_ADDR);
    XGpio_Initialize(&display, DISPLAY_ADDR);

    int count = 0;
    u32 old_buttons = 0;
    XGpio_DiscreteWrite(&display, 1, to_digits(count));
    xil_printf("\r\nReady. Flip a switch or press BTN0, BTN1, BTN2\r\n");

    while (1) {
        u32 switches = XGpio_DiscreteRead(&inputs, 1);   // 12 bits, one per switch
        u32 buttons  = XGpio_DiscreteRead(&inputs, 2);   // 4 bits, one per button
        u32 pressed  = buttons & ~old_buttons;           // down now, but not last time
        old_buttons  = buttons;

        XGpio_DiscreteWrite(&leds, 1, switches & 0x3FF); // there are only ten LEDs

        if (pressed) {
            if ((pressed & 1) && count < 9999) count++;
            if ((pressed & 2) && count > 0)    count--;
            if (pressed & 4)                   count = 0;
            XGpio_DiscreteWrite(&display, 1, to_digits(count));
            xil_printf("count %d\r\n", count);
        }
        usleep(20000);                                   // 20 ms, ignores contact bounce
    }
}

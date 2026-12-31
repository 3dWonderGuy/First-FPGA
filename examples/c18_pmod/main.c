// Pmod connectors: eight lights in JB, four buttons in JC (the pin 1 to 4 row).
// A light runs along JB. Holding a button on JC lights the same LED on the board.
// BTN0 = other direction. BTN3 = test all pins. UNPLUG everything before that test.
#include "pmod.h"
#include "xgpio.h"
#include "xil_printf.h"
#include "sleep.h"

static const char *const names[] = {
    "JA2", "JA3", "JA4", "JA7", "JA8", "JA9", "JA10",
    "JB1", "JB2", "JB3", "JB4", "JB7", "JB8", "JB9", "JB10",
    "JC1", "JC2", "JC3", "JC4", "JC7", "JC8", "JC9", "JC10",
};
static const int lights[8]  = {JB1, JB2, JB3, JB4, JB7, JB8, JB9, JB10};
static const int buttons[4] = {JC1, JC2, JC3, JC4};
static XGpio leds, inputs;

// Drive each pin to 0 and 1, and read back what is really on it
static void test_pins(void)
{
    int bad = 0;
    for (int pin = JA2; pin < PMOD_END; pin++) {
        pin_write(pin, 1); usleep(100); int high = pin_read(pin);
        pin_write(pin, 0); usleep(100); int low  = pin_read(pin);
        pin_input(pin);
        if (high != 1 || low != 0) {
            xil_printf("%s: problem (wrote 1 0, read %d %d)\r\n", names[pin - JA2], high, low);
            bad++;
        }
    }
    xil_printf("%d pins tested, %d with a problem\r\n", PMOD_END - JA2, bad);
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&inputs, XPAR_GPIO_IN_BASEADDR);
    if (!pmod_start()) {
        xil_printf("Pmod init failed\r\n");
        return 1;
    }
    for (int pin = JA2; pin < PMOD_END; pin++) pin_input(pin);   // safe start: only listen
    xil_printf("\r\nPmods. Lights in JB, buttons in JC. BTN3 = pin test (unplug first)\r\n");

    int place = 0, step = 1;
    u32 old = 0;
    while (1) {
        u32 now = XGpio_DiscreteRead(&inputs, 2), pressed = now & ~old;
        old = now;
        if (pressed & 1) step = -step;
        if (pressed & 8) test_pins();

        for (int i = 0; i < 8; i++) pin_write(lights[i], i == place);
        place = (place + step) & 7;

        u32 held = 0;
        for (int i = 0; i < 4; i++) held |= (u32)pin_read(buttons[i]) << i;
        XGpio_DiscreteWrite(&leds, 1, held);
        usleep(100000);
    }
}

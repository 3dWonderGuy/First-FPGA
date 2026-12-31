// Sound meter. The louder it is, the more LEDs light up.
// The display shows the loudest moment. BTN0 = forget it and start again.
// Needs the sound circuit (the starter circuit with the microphone added).
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// Loudness for the first LED. Each next LED needs 1.6 times as much.
// Too sensitive? Make it bigger.
#define FIRST_LED  80

static XGpio leds, inputs, display, sound;

static u32 to_digits(int n)
{
    u32 out = 0;
    for (int place = 0; place < 4; place++, n /= 10)
        out |= (u32)(n % 10) << (4 * place);
    return out;
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&inputs, XPAR_GPIO_IN_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    XGpio_Initialize(&sound, XPAR_GPIO_SOUND_BASEADDR);
    XGpio_DiscreteWrite(&display, 1, 0);
    xil_printf("\r\nMake some noise. BTN0 = start again\r\n");

    usleep(500000);                      // the microphone needs a moment to wake up
    u32 old_count = 0;
    int bar = 0, highest = 0, loudest = 0, results = 0;

    while (1) {
        if (XGpio_DiscreteRead(&inputs, 2) & 1) highest = 0;

        u32 result = XGpio_DiscreteRead(&sound, 1);
        int level = result & 0xFFFF;
        u32 count = result >> 16;
        if (count == old_count) continue;        // nothing new yet
        old_count = count;

        // How many LEDs? Count how often the limit fits under the level.
        int wanted = 0;
        for (int limit = FIRST_LED; wanted < 10 && level >= limit; limit = limit * 8 / 5)
            wanted++;

        if (wanted > bar) bar = wanted;          // jump up at once
        else if (bar > wanted && count % 2) bar--;   // sink slowly, easier to see
        XGpio_DiscreteWrite(&leds, 1, (1u << bar) - 1);

        if (level > highest) highest = level;
        XGpio_DiscreteWrite(&display, 1, to_digits(highest > 9999 ? 9999 : highest));

        if (level > loudest) loudest = level;
        if (++results == 38) {                   // about once a second
            xil_printf("loudest in this second: %d\r\n", loudest);
            results = 0;
            loudest = 0;
        }
    }
}

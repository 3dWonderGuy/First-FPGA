// Turn the thumbwheel to choose a colour. LD10 shows it steadily,
// LD11 breathes in the same colour. The display shows the colour number, 0 to 359.
// Needs the starter circuit.
#include "xadcps.h"
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

#define WHEEL_MAX  4095
#define BRIGHTEST  80        // 255 is full power, which is hard to look at

static XAdcPs adc;
static XGpio lights, display;

static int wheel_start(void)
{
    XAdcPs_Config *config = XAdcPs_LookupConfig(XPAR_XXADCPS_0_BASEADDR);
    if (config == NULL ||
        XAdcPs_CfgInitialize(&adc, config, config->BaseAddress) != XST_SUCCESS)
        return 0;
    XAdcPs_SetSequencerMode(&adc, XADCPS_SEQ_MODE_SAFE);
    XAdcPs_SetSeqChEnables(&adc, XADCPS_SEQ_CH_VPVN);
    XAdcPs_SetSequencerMode(&adc, XADCPS_SEQ_MODE_CONTINPASS);
    return 1;
}

// How strong one colour is on the wheel. "centre" is where it is purest.
// Full within 60 degrees of it, then fading to nothing at 120.
static int strength(int hue, int centre)
{
    int away = hue - centre;
    if (away < 0) away = -away;
    if (away > 180) away = 360 - away;       // the colour wheel is a circle
    if (away <= 60) return 255;
    if (away >= 120) return 0;
    return (120 - away) * 255 / 60;
}

// level: 0 to 255. Squaring makes the steps look even to your eye.
static u32 make_colour(int hue, int level)
{
    int power = level * level / 255 * BRIGHTEST / 255;
    u32 red   = strength(hue, 0)   * power / 255;
    u32 green = strength(hue, 120) * power / 255;
    u32 blue  = strength(hue, 240) * power / 255;
    return red << 16 | green << 8 | blue;
}

static u32 to_digits(int n)
{
    return (n % 10) | (n / 10 % 10) << 4 | (n / 100 % 10) << 8;
}

int main(void)
{
    XGpio_Initialize(&lights, XPAR_GPIO_RGB_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    if (!wheel_start()) {
        xil_printf("ADC init failed\r\n");
        return 1;
    }
    xil_printf("\r\nTurn the thumbwheel to choose a colour\r\n");

    int smooth = 0, last = -100, breath = 0, step = 2;
    while (1) {
        int value = XAdcPs_GetAdcData(&adc, XADCPS_CH_VPVN) >> 4;
        smooth += (value * 16 - smooth) / 8;             // less flicker
        int hue = smooth / 16 * 359 / WHEEL_MAX;

        breath += step;                                  // up, down, up, down
        if (breath >= 254 || breath <= 0) step = -step;

        u32 steady = make_colour(hue, 255);
        XGpio_DiscreteWrite(&lights, 1, steady);                      // LD10
        XGpio_DiscreteWrite(&lights, 2, make_colour(hue, breath));    // LD11
        XGpio_DiscreteWrite(&display, 1, to_digits(hue) | 0x8 << 20); // hide digit 4

        if (hue - last > 5 || last - hue > 5) {
            xil_printf("colour %d = 0x%06x\r\n", hue, (unsigned int)steady);
            last = hue;
        }
        usleep(10000);
    }
}

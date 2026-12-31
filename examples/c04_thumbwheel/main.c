// Turn the thumbwheel: LD0 to LD9 show its position as a bar.
#include "xadcps.h"
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// The largest reading. Turn the wheel to its end and put that number here.
#define WHEEL_MAX 4095

static XAdcPs adc;
static XGpio leds;

int main(void)
{
    XAdcPs_Config *config = XAdcPs_LookupConfig(XPAR_XXADCPS_0_BASEADDR);
    if (config == NULL ||
        XAdcPs_CfgInitialize(&adc, config, config->BaseAddress) != XST_SUCCESS) {
        xil_printf("ADC init failed\r\n");
        return 1;
    }
    // Measure the thumbwheel input (VP/VN) again and again
    XAdcPs_SetSequencerMode(&adc, XADCPS_SEQ_MODE_SAFE);
    XAdcPs_SetSeqChEnables(&adc, XADCPS_SEQ_CH_VPVN);
    XAdcPs_SetSequencerMode(&adc, XADCPS_SEQ_MODE_CONTINPASS);

    XGpio_Initialize(&leds, XPAR_XGPIO_0_BASEADDR);
    XGpio_SetDataDirection(&leds, 1, 0);

    xil_printf("\r\nTurn the thumbwheel\r\n");
    int last = -100;
    while (1) {
        // 12 useful bits at the top of 16
        int value = XAdcPs_GetAdcData(&adc, XADCPS_CH_VPVN) >> 4;

        int count = (value * 10 + WHEEL_MAX / 2) / WHEEL_MAX;   // 0 to 10 LEDs
        if (count > 10) count = 10;
        XGpio_DiscreteWrite(&leds, 1, (1u << count) - 1);

        int change = value - last;
        if (change > 20 || change < -20) {       // print only real movement
            xil_printf("%d, %d LEDs\r\n", value, count);
            last = value;
        }
        usleep(50000);
    }
}

// Type a letter on the computer and the board reacts.
// 0-9: flip that LED.  r g b: LD8 colour.  o: all off.
#include "xgpio.h"
#include "xgpiops.h"
#include "xuartps_hw.h"
#include "xparameters.h"
#include "xil_printf.h"

#define LD8_BLUE   16
#define LD8_RED    17
#define LD8_GREEN  18

static XGpio leds;       // LD0 to LD9, through the FPGA
static XGpioPs pins;     // LD8, on the processor

static void set_colour(int red, int green, int blue)
{
    XGpioPs_WritePin(&pins, LD8_RED, red);
    XGpioPs_WritePin(&pins, LD8_GREEN, green);
    XGpioPs_WritePin(&pins, LD8_BLUE, blue);
}

static void help(void)
{
    xil_printf("\r\n0-9 = flip an LED, r g b = colour, o = all off\r\n");
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_XGPIO_0_BASEADDR);
    XGpio_SetDataDirection(&leds, 1, 0);

    XGpioPs_Config *config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
    XGpioPs_CfgInitialize(&pins, config, config->BaseAddr);
    for (int pin = LD8_BLUE; pin <= LD8_GREEN; pin++) {
        XGpioPs_SetDirectionPin(&pins, pin, 1);
        XGpioPs_SetOutputEnablePin(&pins, pin, 1);
    }

    u32 lights = 0;                              // one bit per LED
    XGpio_DiscreteWrite(&leds, 1, lights);
    set_colour(0, 0, 0);
    help();

    while (1) {
        char key = XUartPs_RecvByte(XPAR_XUARTPS_1_BASEADDR);   // waits for a key

        if (key >= '0' && key <= '9') {
            int n = key - '0';                   // '3' becomes 3
            lights ^= 1u << n;                   // flip one bit
            XGpio_DiscreteWrite(&leds, 1, lights);
            xil_printf("LD%d %s\r\n", n, (lights >> n) & 1 ? "on" : "off");
        } else if (key == 'r') {
            set_colour(1, 0, 0);
            xil_printf("red\r\n");
        } else if (key == 'g') {
            set_colour(0, 1, 0);
            xil_printf("green\r\n");
        } else if (key == 'b') {
            set_colour(0, 0, 1);
            xil_printf("blue\r\n");
        } else if (key == 'o') {
            lights = 0;
            XGpio_DiscreteWrite(&leds, 1, lights);
            set_colour(0, 0, 0);
            xil_printf("all off\r\n");
        } else {
            help();
        }
    }
}

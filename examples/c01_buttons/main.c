// Buttons and a colour LED, using only the processor's own pins.
// BTN4: next colour.  BTN5: light off.
#include "xgpiops.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// Processor (MIO) pin numbers on the Blackboard rev D
#define LD8_BLUE   16
#define LD8_RED    17
#define LD8_GREEN  18
#define BTN4       50
#define BTN5       51

static XGpioPs pins;

// Each value is 1 for on, 0 for off
static void set_colour(int red, int green, int blue)
{
    XGpioPs_WritePin(&pins, LD8_RED, red);
    XGpioPs_WritePin(&pins, LD8_GREEN, green);
    XGpioPs_WritePin(&pins, LD8_BLUE, blue);
}

static void make_output(int pin)
{
    XGpioPs_SetDirectionPin(&pins, pin, 1);      // 1 = output
    XGpioPs_SetOutputEnablePin(&pins, pin, 1);
}

int main(void)
{
    XGpioPs_Config *config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
    if (config == NULL ||
        XGpioPs_CfgInitialize(&pins, config, config->BaseAddr) != XST_SUCCESS) {
        xil_printf("GPIO init failed\r\n");
        return 1;
    }

    make_output(LD8_RED);
    make_output(LD8_GREEN);
    make_output(LD8_BLUE);
    XGpioPs_SetDirectionPin(&pins, BTN4, 0);     // 0 = input
    XGpioPs_SetDirectionPin(&pins, BTN5, 0);

    const char *names[] = {"red", "green", "blue"};
    int colour = 0;
    int old4 = 0, old5 = 0;

    set_colour(1, 0, 0);
    xil_printf("\r\nReady. BTN4 = next colour, BTN5 = off\r\n");

    while (1) {
        int new4 = XGpioPs_ReadPin(&pins, BTN4);
        int new5 = XGpioPs_ReadPin(&pins, BTN5);

        if (new4 && !old4) {                     // just pressed
            colour = (colour + 1) % 3;
            set_colour(colour == 0, colour == 1, colour == 2);
            xil_printf("BTN4: %s\r\n", names[colour]);
        }
        if (new5 && !old5) {
            set_colour(0, 0, 0);
            xil_printf("BTN5: off\r\n");
        }

        old4 = new4;
        old5 = new5;
        usleep(20000);                           // 20 ms, ignores contact bounce
    }
}

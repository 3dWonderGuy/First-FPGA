// Names and small functions for the three Pmod connectors.
// Copy this file into your own project. Works with the starter circuit.
#ifndef PMOD_H
#define PMOD_H
#include "xgpiops.h"

// Pin numbers as printed for Pmods: 1 to 4 in one row, 7 to 10 in the other.
// (5 and 11 are ground, 6 and 12 are 3.3 V.)
// JA pin 1 is not here: the chip pin F16 is kept for sound.
enum {
    JA2 = 54, JA3, JA4, JA7, JA8, JA9, JA10,
    JB1, JB2, JB3, JB4, JB7, JB8, JB9, JB10,
    JC1, JC2, JC3, JC4, JC7, JC8, JC9, JC10,
    PMOD_END
};

static XGpioPs pmod_pins;

static inline int pmod_start(void)
{
    XGpioPs_Config *config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
    return config != NULL &&
           XGpioPs_CfgInitialize(&pmod_pins, config, config->BaseAddr) == XST_SUCCESS;
}
static inline void pin_input(int pin)            // listen: the module drives the pin
{
    XGpioPs_SetOutputEnablePin(&pmod_pins, pin, 0);
    XGpioPs_SetDirectionPin(&pmod_pins, pin, 0);
}
static inline void pin_write(int pin, int value) // the board drives the pin
{
    XGpioPs_WritePin(&pmod_pins, pin, value);
    XGpioPs_SetDirectionPin(&pmod_pins, pin, 1);
    XGpioPs_SetOutputEnablePin(&pmod_pins, pin, 1);
}
static inline int pin_read(int pin)
{
    return XGpioPs_ReadPin(&pmod_pins, pin);
}
#endif

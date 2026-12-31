// Turn a servo with the thumbwheel. The signal goes to servo connectors 1 to 4.
// BTN0 = swing from side to side by itself, and back to the thumbwheel.
// BTN1 = signal off: the servo goes loose. Press again for on.
// The display shows the angle, 0 to 180. Uses the starter circuit.
#include "xadcps.h"
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// Pulse length at 0 and 180 degrees, in microseconds. Servos differ.
// 1000 to 2000 is safe for all. If yours turns less than half a circle,
// try 900 and 2100, and so on. Stop if it hums at the end: it is pushing against its stop.
#define PULSE_MIN  1000
#define PULSE_MAX  2000
#define WHEEL_MAX  4095
#define STEP       2             // degrees every 20 ms: keeps the movement gentle

static XAdcPs adc;
static XGpio inputs, display, servo, leds;

static int wheel_start(void)
{
    XAdcPs_Config *config = XAdcPs_LookupConfig(XPAR_XXADCPS_0_BASEADDR);
    if (config == NULL ||
        XAdcPs_CfgInitialize(&adc, config, config->BaseAddress) != XST_SUCCESS)
        return 0;
    XAdcPs_SetSequencerMode(&adc, XADCPS_SEQ_MODE_SAFE);
    XAdcPs_SetSeqChEnables(&adc, XADCPS_SEQ_CH_VPVN);
    XAdcPs_SetSequencerMode(&adc, XADCPS_SEQ_MODE_CONTINPASS);
    usleep(10000);
    return 1;
}

static void send(int pulse)      // the same pulse to all four connectors. 0 = no signal
{
    u32 both = (u32)pulse << 16 | pulse;
    XGpio_DiscreteWrite(&servo, 1, both);
    XGpio_DiscreteWrite(&servo, 2, both);
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&inputs, XPAR_GPIO_IN_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    XGpio_Initialize(&servo, XPAR_GPIO_SERVO_BASEADDR);
    send(0);
    if (!wheel_start()) {
        xil_printf("Thumbwheel init failed\r\n");
        return 1;
    }
    xil_printf("\r\nServo. Thumbwheel = angle, BTN0 = swing, BTN1 = on or off\r\n");

    int angle = 90, wanted = 90, on = 1, swing = 0, printed = -100;
    u32 old_buttons = 0;
    while (1) {
        u32 buttons = XGpio_DiscreteRead(&inputs, 2), pressed = buttons & ~old_buttons;
        old_buttons = buttons;
        if (pressed & 1) { swing = !swing; wanted = 180; }
        if (pressed & 2) on = !on;

        if (swing) {
            if (angle == wanted) wanted = 180 - wanted;      // at one end: go to the other
        } else {
            int wheel = XAdcPs_GetAdcData(&adc, XADCPS_CH_VPVN) >> 4;
            int target = wheel * 180 / WHEEL_MAX;
            // The reading always trembles a little. Follow only real movement.
            if (target > wanted + 1 || target < wanted - 1) wanted = target;
        }

        // Go there in small steps, never in one jump
        if (angle < wanted) angle += wanted - angle < STEP ? wanted - angle : STEP;
        if (angle > wanted) angle -= angle - wanted < STEP ? angle - wanted : STEP;

        int pulse = PULSE_MIN + angle * (PULSE_MAX - PULSE_MIN) / 180;
        send(on ? pulse : 0);
        XGpio_DiscreteWrite(&leds, 1, on ? 1u << (angle * 9 / 180) : 0);
        XGpio_DiscreteWrite(&display, 1, 1u << 23 |
                            (angle / 100) << 8 | (angle / 10 % 10) << 4 | angle % 10);
        if (angle == wanted && angle != printed) {
            xil_printf("%d degrees, pulse %d us\r\n", angle, on ? pulse : 0);
            printed = angle;
        }
        usleep(20000);                                       // one servo signal every 20 ms
    }
}

// How far did I turn? Leave the board flat and turn it on the table.
// The display shows the angle in degrees, one LED shows the direction.
// BTN0 = this is zero now. Keep the board still for the first two seconds.
// Uses the starter circuit.
#include "xgpio.h"
#include "xspips.h"
#include "xiltimer.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// Gyroscope registers of the LSM9DS1
#define WHO_AM_I    0x0F
#define CTRL_REG1_G 0x10
#define STATUS      0x17
#define OUT_Z_L_G   0x1C
#define READ        0x80
#define TICKS_PER_SECOND (COUNTS_PER_SECOND)     // the library forgot the brackets

static XGpio leds, inputs, display;
static XSpiPs spi;

static void read_regs(u8 reg, u8 *out, int count)
{
    u8 send[8] = {reg | READ}, receive[8];
    XSpiPs_PolledTransfer(&spi, send, receive, count + 1);
    for (int i = 0; i < count; i++) out[i] = receive[i + 1];
}

static int sensor_start(void)
{
    XSpiPs_Config *config = XSpiPs_LookupConfig(XPAR_XSPIPS_0_BASEADDR);
    if (config == NULL ||
        XSpiPs_CfgInitialize(&spi, config, config->BaseAddress) != XST_SUCCESS)
        return 0;
    XSpiPs_SetOptions(&spi, XSPIPS_MASTER_OPTION | XSPIPS_FORCE_SSELECT_OPTION |
                            XSPIPS_CLK_ACTIVE_LOW_OPTION | XSPIPS_CLK_PHASE_1_OPTION);
    XSpiPs_SetClkPrescaler(&spi, XSPIPS_CLK_PRESCALE_64);
    XSpiPs_SetSlaveSelect(&spi, 0);
    u8 id = 0;
    read_regs(WHO_AM_I, &id, 1);
    if (id != 0x68) return 0;
    u8 start[2] = {CTRL_REG1_G, 0x60};           // 119 readings a second, up to 245 degrees/s
    XSpiPs_PolledTransfer(&spi, start, NULL, 2);
    usleep(300000);                              // it needs a moment to start up
    return 1;
}

// Wait for a new reading of the turning speed around the upright axis
static int turning_speed(void)
{
    u8 status, raw[2];
    do read_regs(STATUS, &status, 1); while (!(status & 2));
    read_regs(OUT_Z_L_G, raw, 2);
    return (s16)(raw[0] | raw[1] << 8);
}

static void show(int degrees)                    // 0 to 359
{
    XGpio_DiscreteWrite(&display, 1, 1u << 23 | (degrees / 100) << 8 |
                        (degrees / 10 % 10) << 4 | degrees % 10);
    XGpio_DiscreteWrite(&leds, 1, 1u << (degrees / 36));
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&inputs, XPAR_GPIO_IN_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    if (!sensor_start()) {
        xil_printf("Motion sensor did not answer\r\n");
        return 1;
    }

    // Even at rest the sensor does not say 0. Measure that error and subtract it.
    xil_printf("\r\nGyroscope. Keep the board still...\r\n");
    s64 sum = 0;
    for (int i = 0; i < 240; i++) sum += turning_speed();
    int offset256 = (int)(sum * 256 / 240);      // times 256, to keep the fraction
    xil_printf("Error at rest: %d. Now turn the board\r\n", offset256 / 256);

    // One count is 0.00875 degrees a second. Angle = speed x time, added up.
    s64 angle = 0;                               // in millionths of a degree
    XTime before, now;
    XTime_GetTime(&before);
    int last_printed = 0;
    while (1) {
        int speed256 = turning_speed() * 256 - offset256;
        XTime_GetTime(&now);
        s64 micros = (s64)(now - before) * 1000000 / TICKS_PER_SECOND;
        before = now;
        angle += speed256 * micros * 875 / 25600000;

        if (XGpio_DiscreteRead(&inputs, 2) & 1) angle = 0;

        int tenths = (int)(angle / 100000);
        int degrees = (tenths / 10) % 360;
        if (degrees < 0) degrees += 360;
        show(degrees);

        if (tenths - last_printed > 50 || last_printed - tenths > 50) {
            int size = tenths < 0 ? -tenths : tenths;
            xil_printf("%s%d.%d degrees\r\n", tenths < 0 ? "-" : "", size / 10, size % 10);
            last_printed = tenths;
        }
    }
}

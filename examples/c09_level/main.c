// A digital level. Tilt the board: a light moves along LD0 to LD9 and the
// display shows the angle in degrees.
// BTN0 = "this is flat".  SW0 = measure the other direction.
// Needs the starter circuit.
#include <math.h>
#include "xgpio.h"
#include "xspips.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// Register numbers from the LSM9DS1 datasheet
#define WHO_AM_I      0x0F
#define CTRL_REG6_XL  0x20
#define OUT_X_L_XL    0x28
#define READ          0x80      // first bit 1 = read, 0 = write

static XGpio leds, inputs, display;
static XSpiPs spi;

// SPI sends and receives at the same time, so the answer to the
// first byte arrives while we send the second one.
static void write_reg(u8 reg, u8 value)
{
    u8 data[2] = {reg, value};
    XSpiPs_PolledTransfer(&spi, data, NULL, 2);
}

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
    // The processor leads. The clock rests high and data is read on its second edge.
    XSpiPs_SetOptions(&spi, XSPIPS_MASTER_OPTION | XSPIPS_FORCE_SSELECT_OPTION |
                            XSPIPS_CLK_ACTIVE_LOW_OPTION | XSPIPS_CLK_PHASE_1_OPTION);
    XSpiPs_SetClkPrescaler(&spi, XSPIPS_CLK_PRESCALE_64);
    XSpiPs_SetSlaveSelect(&spi, 0);          // 0 = accelerometer and gyroscope

    u8 id = 0;
    read_regs(WHO_AM_I, &id, 1);
    xil_printf("\r\nSensor ID 0x%02x (0x68 is right)\r\n", id);
    if (id != 0x68) return 0;
    write_reg(CTRL_REG6_XL, 0x60);           // 119 measurements a second, up to 2 g
    usleep(100000);
    return 1;
}

static void show_angle(int degrees)
{
    int n = degrees < 0 ? -degrees : degrees;
    u32 value = (n % 10) | (n / 10 % 10) << 4;
    u32 hide = n < 10 ? 0xE : 0xC;           // switch off the digits we do not need
    XGpio_DiscreteWrite(&display, 1, value | hide << 20);
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&inputs, XPAR_GPIO_IN_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);

    if (!sensor_start()) {
        xil_printf("The sensor did not answer\r\n");
        return 1;
    }
    xil_printf("Tilt the board. BTN0 = flat, SW0 = other direction\r\n");

    float smooth[2] = {0, 0}, flat[2] = {0, 0};
    int loops = 0;

    while (1) {
        u8 raw[6];
        read_regs(OUT_X_L_XL, raw, 6);
        float x = (s16)(raw[0] | raw[1] << 8);
        float y = (s16)(raw[2] | raw[3] << 8);
        float z = (s16)(raw[4] | raw[5] << 8);

        // Gravity points down. How much of it each side feels gives the angle.
        float now[2] = {
            atan2f(x, sqrtf(y * y + z * z)) * 57.3f,
            atan2f(y, sqrtf(x * x + z * z)) * 57.3f,
        };
        for (int i = 0; i < 2; i++)          // keep most of the old value: less shaking
            smooth[i] += (now[i] - smooth[i]) * 0.2f;

        if (XGpio_DiscreteRead(&inputs, 2) & 1) {
            flat[0] = smooth[0];
            flat[1] = smooth[1];
        }

        int side = XGpio_DiscreteRead(&inputs, 1) & 1;
        int angle = (int)roundf(smooth[side] - flat[side]);

        int place = (angle + 25) / 5;        // one LED for every 5 degrees
        if (angle < -25 || place < 0) place = 0;
        if (place > 9) place = 9;
        XGpio_DiscreteWrite(&leds, 1, 1u << place);
        show_angle(angle);

        if (++loops % 50 == 0)
            xil_printf("%s %d degrees\r\n", side ? "Y" : "X", angle);
        usleep(10000);
    }
}

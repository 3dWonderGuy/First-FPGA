// A picture on an HDMI screen.
// First: colour bars. BTN0 = change between the bars and a square.
// Tilt the board to move the square. BTN1 = next colour. BTN2 = back to the middle.
// Needs the HDMI circuit.
#include "xgpio.h"
#include "xspips.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

#define SCREEN_W  640
#define SCREEN_H  480
#define SQUARE    40

// Motion sensor registers, as in the digital level project
#define WHO_AM_I      0x0F
#define CTRL_REG6_XL  0x20
#define OUT_X_L_XL    0x28
#define READ          0x80

static XGpio inputs, display, hdmi;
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
    u8 start[2] = {CTRL_REG6_XL, 0x60};
    XSpiPs_PolledTransfer(&spi, start, NULL, 2);
    usleep(100000);
    return 1;
}

static int keep_between(int value, int low, int high)
{
    return value < low ? low : value > high ? high : value;
}

// Tilt to speed. A small tilt does nothing, so the square can rest.
static int speed(int raw)
{
    if (raw > -800 && raw < 800) return 0;
    return raw / 100;                    // in sixteenths of a dot per picture
}

int main(void)
{
    XGpio_Initialize(&inputs, XPAR_GPIO_IN_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    XGpio_Initialize(&hdmi, XPAR_GPIO_HDMI_BASEADDR);
    XGpio_DiscreteWrite(&display, 1, 0);

    int have_sensor = sensor_start();
    xil_printf("\r\nHDMI picture. BTN0 = bars or square\r\n");
    if (!have_sensor) xil_printf("No motion sensor: the square will not move\r\n");

    const u8 colours[] = {0xE0, 0xFC, 0x1C, 0x1F, 0xE3, 0xFF};   // red, yellow, green, light blue, pink, white
    int colour = 0, square = 0;
    int x = (SCREEN_W - SQUARE) / 2 * 16, y = (SCREEN_H - SQUARE) / 2 * 16;
    u32 old_buttons = 0, old_picture = 0;
    int plugged = -1;

    while (1) {
        // The circuit counts its pictures. Move once per picture, not faster.
        u32 status = XGpio_DiscreteRead(&hdmi, 2);
        u32 picture = status >> 16;
        if (picture == old_picture) continue;
        old_picture = picture;

        int now = status & 1;
        if (now != plugged) {
            plugged = now;
            xil_printf(now ? "Screen connected\r\n" : "No screen connected\r\n");
        }

        u32 buttons = XGpio_DiscreteRead(&inputs, 2);
        u32 pressed = buttons & ~old_buttons;
        old_buttons = buttons;
        if (pressed & 1) square = !square;
        if (pressed & 2) colour = (colour + 1) % 6;
        if (pressed & 4) {
            x = (SCREEN_W - SQUARE) / 2 * 16;
            y = (SCREEN_H - SQUARE) / 2 * 16;
        }

        if (square && have_sensor) {
            u8 raw[4];
            read_regs(OUT_X_L_XL, raw, 4);
            // If it moves the wrong way, change + to - here
            x = keep_between(x + speed((s16)(raw[0] | raw[1] << 8)), 0, (SCREEN_W - SQUARE) * 16);
            y = keep_between(y + speed((s16)(raw[2] | raw[3] << 8)), 0, (SCREEN_H - SQUARE) * 16);
        }

        XGpio_DiscreteWrite(&hdmi, 1, (u32)square << 31 | colours[colour] << 20 |
                                      (y / 16) << 10 | x / 16);
    }
}

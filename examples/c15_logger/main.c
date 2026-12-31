// Temperature logger. Writes the temperature to a file on the SD card every 5 seconds.
// Each start makes a new file: LOG00.CSV, LOG01.CSV and so on.
// The display shows the temperature. LD0 blinks at each save.
// BTN0 = stop and close the file. LD9 on = you may take the card out.
// Uses the starter circuit, and the xilffs library for files.
#include "ff.h"
#include "xgpio.h"
#include "xiicps.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "xiltimer.h"
#include "sleep.h"
#include <stdio.h>
#include <string.h>

#define SENSOR         0x48              // the sensor's I2C address
#define SECONDS_APART  5
// The library writes this number as "666666687/2" without brackets. Without ours,
// "ticks / COUNTS_PER_SECOND" would divide by 2 instead of multiplying: 4 times too slow.
#define TICKS_PER_SECOND (COUNTS_PER_SECOND)
#define NOT_USED(d)    (1u << (20 + (d)))   // switches one digit of the display off

static XGpio leds, buttons, display;
static XIicPs i2c;
static FATFS card;
static FIL file;

// Show what went wrong: E and a number. The guide explains the numbers.
static int fail(const char *what, int code)
{
    xil_printf("%s failed, code %d\r\n", what, code);
    XGpio_DiscreteWrite(&display, 1, 0xE00 | (code / 10 % 10) << 4 | code % 10 | NOT_USED(3));
    return 1;
}

static int sensor_start(void)
{
    XIicPs_Config *config = XIicPs_LookupConfig(XPAR_XIICPS_0_BASEADDR);
    if (config == NULL ||
        XIicPs_CfgInitialize(&i2c, config, config->BaseAddress) != XST_SUCCESS)
        return 0;
    XIicPs_SetSClk(&i2c, 100000);
    u8 data[2];                          // the first reading can be wrong: throw it away
    XIicPs_MasterRecvPolled(&i2c, data, 2, SENSOR);
    sleep(1);
    return 1;
}

// Temperature in thousandths of a degree. Gives 0 back if the sensor did not answer.
static int read_temperature(int *milli)
{
    u8 data[2];
    // Read twice and use the second. After a pause, the first can still hold the old
    // whole degrees: 30.875 was followed by 30.000 when it was really 31.000.
    for (int i = 0; i < 2; i++) {
        if (XIicPs_MasterRecvPolled(&i2c, data, 2, SENSOR) != XST_SUCCESS) return 0;
        usleep(2000);
    }
    *milli = (s16)((data[0] << 8) | data[1]) / 32 * 125;
    return 1;
}

// For example 23.4: the digits 2 3 4 with a point after the 3
static void show(int milli)
{
    int tenths = (milli < 0 ? -milli : milli) / 100;
    u32 digits = (tenths / 100 % 10) << 8 | (tenths / 10 % 10) << 4 | tenths % 10;
    XGpio_DiscreteWrite(&display, 1, digits | 1u << 17 | NOT_USED(3));
}

// Write one line and make sure it is really on the card
static FRESULT save(const char *line)
{
    UINT written;
    FRESULT r = f_write(&file, line, strlen(line), &written);
    if (r == FR_OK && written < strlen(line)) r = FR_DENIED;      // the card is full
    return r == FR_OK ? f_sync(&file) : r;
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&buttons, XPAR_GPIO_IN_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    XGpio_DiscreteWrite(&leds, 1, 0);
    xil_printf("\r\nTemperature logger\r\n");

    if (!sensor_start()) return fail("Sensor", 99);

    FRESULT r = f_mount(&card, "0:/", 1);
    if (r != FR_OK) return fail("Finding the card", r);

    // Try LOG00, LOG01 ... FA_CREATE_NEW refuses a name that exists,
    // so an old log is never overwritten.
    char name[16];
    r = FR_EXIST;
    for (int n = 0; n < 100 && r == FR_EXIST; n++) {
        snprintf(name, sizeof name, "0:/LOG%02d.CSV", n);
        r = f_open(&file, name, FA_CREATE_NEW | FA_WRITE);
    }
    if (r != FR_OK) return fail("Making the file", r);
    r = save("seconds,celsius\r\n");
    if (r != FR_OK) return fail("Saving", r);
    xil_printf("Saving to %s. BTN0 = stop\r\n", name + 3);

    XTime start, now;
    XTime_GetTime(&start);
    int next = 0;                        // when to save again, in seconds

    while (!(XGpio_DiscreteRead(&buttons, 2) & 1)) {
        XTime_GetTime(&now);
        int seconds = (now - start) / TICKS_PER_SECOND;
        if (seconds < next) continue;
        next += SECONDS_APART;

        int milli;
        if (!read_temperature(&milli)) {
            xil_printf("No answer from the sensor\r\n");
            continue;
        }
        show(milli);

        int size = milli < 0 ? -milli : milli;
        char line[40];
        snprintf(line, sizeof line, "%d,%s%d.%03d\r\n", seconds,
                 milli < 0 ? "-" : "", size / 1000, size % 1000);

        XGpio_DiscreteWrite(&leds, 1, 1);
        r = save(line);
        usleep(100000);                  // long enough to see the blink
        XGpio_DiscreteWrite(&leds, 1, 0);
        if (r != FR_OK) return fail("Saving", r);
        xil_printf("%s", line);
    }

    r = f_close(&file);
    if (r != FR_OK) return fail("Closing the file", r);
    f_mount(NULL, "0:/", 0);
    XGpio_DiscreteWrite(&leds, 1, 1 << 9);
    xil_printf("Stopped. You may take the card out.\r\n");
    return 0;
}

// Reads the LM75B temperature sensor once a second.
#include "xiicps.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

#define SENSOR 0x48                              // the sensor's I2C address

static XIicPs i2c;

int main(void)
{
    XIicPs_Config *config = XIicPs_LookupConfig(XPAR_XIICPS_0_BASEADDR);
    if (config == NULL ||
        XIicPs_CfgInitialize(&i2c, config, config->BaseAddress) != XST_SUCCESS) {
        xil_printf("I2C init failed\r\n");
        return 1;
    }
    XIicPs_SetSClk(&i2c, 100000);                // 100 kHz

    // The first reading after a start can be wrong, so throw it away
    u8 data[2];
    XIicPs_MasterRecvPolled(&i2c, data, 2, SENSOR);
    sleep(1);

    xil_printf("\r\nTemperature sensor\r\n");
    while (1) {
        // Read twice and use the second. After a pause, the first reading can still
        // hold the old whole degrees, and be wrong by one degree.
        XIicPs_MasterRecvPolled(&i2c, data, 2, SENSOR);
        usleep(2000);
        if (XIicPs_MasterRecvPolled(&i2c, data, 2, SENSOR) != XST_SUCCESS) {
            xil_printf("No answer from the sensor\r\n");
        } else {
            // 11 useful bits at the top of 16. One step is 0.125 degrees.
            s16 raw = (s16)((data[0] << 8) | data[1]);
            int milli = (raw / 32) * 125;        // thousandths of a degree
            int size = milli < 0 ? -milli : milli;
            xil_printf("%s%d.%03d C\r\n", milli < 0 ? "-" : "",
                       size / 1000, size % 1000);
        }
        sleep(1);
    }
}

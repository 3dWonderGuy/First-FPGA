// Switches on the wireless module (ESP32) and passes text both ways
// between the computer and the module.
#include "xgpiops.h"
#include "xuartps.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

#define ESP_NORMAL  25       // 1 = run its program, 0 = wait for new software
#define ESP_ENABLE  26       // 1 = on

#define PC   XPAR_XUARTPS_1_BASEADDR     // to the computer over USB
#define ESP  XPAR_XUARTPS_0_BASEADDR     // to the wireless module

static XGpioPs pins;
static XUartPs esp;

static void set_output(int pin, int value)
{
    XGpioPs_WritePin(&pins, pin, value);
    XGpioPs_SetDirectionPin(&pins, pin, 1);
    XGpioPs_SetOutputEnablePin(&pins, pin, 1);
}

int main(void)
{
    XGpioPs_Config *pin_config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
    XGpioPs_CfgInitialize(&pins, pin_config, pin_config->BaseAddr);
    set_output(ESP_NORMAL, 1);           // chosen before it wakes up
    set_output(ESP_ENABLE, 0);

    XUartPs_Config *esp_config = XUartPs_LookupConfig(ESP);
    XUartPs_CfgInitialize(&esp, esp_config, esp_config->BaseAddress);
    XUartPs_SetBaudRate(&esp, 115200);

    xil_printf("\r\nSwitching the wireless module on\r\n");
    usleep(200000);
    XGpioPs_WritePin(&pins, ESP_ENABLE, 1);

    while (1) {
        if (XUartPs_IsReceiveData(ESP))
            XUartPs_SendByte(PC, XUartPs_RecvByte(ESP));
        if (XUartPs_IsReceiveData(PC))
            XUartPs_SendByte(ESP, XUartPs_RecvByte(PC));
    }
}

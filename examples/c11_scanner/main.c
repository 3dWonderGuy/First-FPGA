// Wi-Fi scanner. BTN0 = search again.
// The display shows how many networks were found. The list goes to the computer.
// It only listens for names. It does not join any network.
// Needs the starter circuit.
#include <stdlib.h>
#include <string.h>
#include "xgpio.h"
#include "xgpiops.h"
#include "xuartps.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

#define ESP_NORMAL  25                   // 1 = run its program
#define ESP_ENABLE  26                   // 1 = on
#define ESP         XPAR_XUARTPS_0_BASEADDR

static XGpio leds, inputs, display;
static XGpioPs pins;
static XUartPs esp;
static char reply[16384];                // everything the module says goes here first

static void set_output(int pin, int value)
{
    XGpioPs_WritePin(&pins, pin, value);
    XGpioPs_SetDirectionPin(&pins, pin, 1);
    XGpioPs_SetOutputEnablePin(&pins, pin, 1);
}

// Collect text until "good" arrives. Returns 0 on ERROR or if it takes too long.
static int wait_for(const char *good, int milliseconds)
{
    int length = 0;
    reply[0] = 0;
    for (int quiet = 0; quiet < milliseconds * 50; ) {
        if (!XUartPs_IsReceiveData(ESP)) {
            usleep(20);
            quiet++;
            continue;
        }
        char c = XUartPs_RecvByte(ESP);
        if (length < (int)sizeof(reply) - 1) {
            reply[length++] = c;
            reply[length] = 0;
        }
        if (c == '\n') {                 // only check when a line is complete
            const char *tail = reply + (length > 12 ? length - 12 : 0);
            if (strstr(tail, good)) return 1;
            if (strstr(tail, "ERROR")) return 0;
        }
    }
    return 0;
}

static int command(const char *text, int milliseconds)
{
    while (*text) XUartPs_SendByte(ESP, *text++);
    XUartPs_SendByte(ESP, '\r');
    XUartPs_SendByte(ESP, '\n');
    return wait_for("OK\r\n", milliseconds);
}

static int esp_start(void)
{
    XGpioPs_Config *pin_config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
    XGpioPs_CfgInitialize(&pins, pin_config, pin_config->BaseAddr);
    set_output(ESP_NORMAL, 1);
    set_output(ESP_ENABLE, 0);

    XUartPs_Config *config = XUartPs_LookupConfig(ESP);
    XUartPs_CfgInitialize(&esp, config, config->BaseAddress);
    XUartPs_SetBaudRate(&esp, 115200);

    usleep(200000);
    XGpioPs_WritePin(&pins, ESP_ENABLE, 1);
    return wait_for("ready\r\n", 5000);
}

// Each network is one line: +CWLAP:(3,"name",-60,"address",1)
static int print_networks(void)
{
    int count = 0;
    char *line = reply;
    while ((line = strstr(line, "+CWLAP:(")) != NULL) {
        char *name = strchr(line, '"');
        char *end = name ? strstr(name, "\",-") : NULL;
        if (end == NULL) break;
        *end = 0;                        // cut the text here, so name stops at the quote
        int signal = atoi(end + 2);      // about -30 is very strong, -90 very weak

        xil_printf("%4d dBm  ", signal);
        for (int level = -90; level < -40; level += 10)
            xil_printf(signal > level ? "#" : ".");
        xil_printf("  %s\r\n", name[1] ? name + 1 : "(hidden name)");
        count++;
        line = end + 1;
    }
    return count;
}

static void show_number(int n)
{
    u32 value = (n % 10) | (n / 10 % 10) << 4;
    XGpio_DiscreteWrite(&display, 1, value | (n < 10 ? 0xE : 0xC) << 20);
}

static void scan(void)
{
    xil_printf("\r\nSearching...\r\n");
    XGpio_DiscreteWrite(&leds, 1, 1);    // LD0 on while searching

    // Mode 1 can search. Remember the old mode, because the module saves it.
    int old_mode = 2;
    if (command("AT+CWMODE?", 1000)) {
        char *found = strstr(reply, "+CWMODE:");
        if (found) old_mode = atoi(found + 8);
    }
    int ok = command("AT+CWMODE=1", 2000) && command("AT+CWLAP", 15000);
    if (ok) {
        int count = print_networks();
        xil_printf("%d networks\r\n", count);
        show_number(count);
    } else {
        xil_printf("The search failed\r\n");
    }

    char restore[] = "AT+CWMODE=0";
    restore[10] = '0' + old_mode;
    if (!command(restore, 2000)) xil_printf("Could not put the old mode back\r\n");
    XGpio_DiscreteWrite(&leds, 1, 0);
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&inputs, XPAR_GPIO_IN_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    XGpio_DiscreteWrite(&leds, 1, 0);
    show_number(0);

    xil_printf("\r\nWaking the wireless module\r\n");
    if (!esp_start()) {
        xil_printf("The module did not answer\r\n");
        return 1;
    }
    command("ATE0", 1000);               // do not repeat my commands back to me
    scan();
    xil_printf("Press BTN0 to search again\r\n");

    while (1) {
        if (XGpio_DiscreteRead(&inputs, 2) & 1) {
            scan();
            xil_printf("Press BTN0 to search again\r\n");
        }
        usleep(20000);
    }
}

// Send messages from a phone to the board over Bluetooth.
//   a number, 0 to 9999      -> shown on the display
//   red, green, blue, off    -> colour of LD10
// Every message is also printed on the computer.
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

static XGpio leds, display, lights;
static XGpioPs pins;
static XUartPs esp;
static char line[256];                   // one line of text from the module

static void set_output(int pin, int value)
{
    XGpioPs_WritePin(&pins, pin, value);
    XGpioPs_SetDirectionPin(&pins, pin, 1);
    XGpioPs_SetOutputEnablePin(&pins, pin, 1);
}

// Read one line. Returns 0 if nothing complete arrives in time.
static int read_line(int milliseconds)
{
    int length = 0;
    for (int quiet = 0; quiet < milliseconds * 50; ) {
        if (!XUartPs_IsReceiveData(ESP)) {
            usleep(20);
            quiet++;
            continue;
        }
        quiet = 0;
        char c = XUartPs_RecvByte(ESP);
        if (c == '\n') {
            line[length] = 0;
            return 1;
        }
        if (c != '\r' && length < (int)sizeof(line) - 1) line[length++] = c;
    }
    return 0;
}

// Send a command and wait for OK
static int command(const char *text)
{
    for (const char *p = text; *p; p++) XUartPs_SendByte(ESP, *p);
    XUartPs_SendByte(ESP, '\r');
    XUartPs_SendByte(ESP, '\n');
    while (read_line(5000)) {
        if (strcmp(line, "OK") == 0) return 1;
        if (strcmp(line, "ERROR") == 0) break;
    }
    xil_printf("This failed: %s\r\n", text);
    return 0;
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
    while (read_line(5000))
        if (strcmp(line, "ready") == 0) return 1;
    return 0;
}

static int bluetooth_start(void)
{
    return command("ATE0")                      // do not repeat my commands
        && command("AT+BLEINIT=2")              // 2 = wait for a phone to connect
        && command("AT+BLEGATTSSRVCRE")         // make the mailboxes
        && command("AT+BLEGATTSSRVSTART")       // open them
        // What everyone nearby can see, in hex: 02 01 06 = normal Bluetooth LE
        // device, 0B 09 = a name of 10 letters follows, then "Blackboard"
        && command("AT+BLEADVDATA=\"0201060B09426C61636B626F617264\"")
        && command("AT+BLEADVSTART");           // become visible
}

static u32 to_digits(int n)
{
    u32 out = 0;
    for (int place = 0; place < 4; place++, n /= 10)
        out |= (u32)(n % 10) << (4 * place);
    return out;
}

static void do_message(const char *text)
{
    xil_printf("Message: %s\r\n", text);
    if      (strcmp(text, "red") == 0)   XGpio_DiscreteWrite(&lights, 1, 0x500000);
    else if (strcmp(text, "green") == 0) XGpio_DiscreteWrite(&lights, 1, 0x005000);
    else if (strcmp(text, "blue") == 0)  XGpio_DiscreteWrite(&lights, 1, 0x000050);
    else if (strcmp(text, "off") == 0)   XGpio_DiscreteWrite(&lights, 1, 0);
    else if (text[0] >= '0' && text[0] <= '9' && strlen(text) <= 4)
        XGpio_DiscreteWrite(&display, 1, to_digits(atoi(text)));
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    XGpio_Initialize(&lights, XPAR_GPIO_RGB_BASEADDR);
    XGpio_DiscreteWrite(&leds, 1, 0);
    XGpio_DiscreteWrite(&display, 1, 0);
    XGpio_DiscreteWrite(&lights, 1, 0);

    xil_printf("\r\nStarting Bluetooth\r\n");
    if (!esp_start() || !bluetooth_start()) {
        xil_printf("Bluetooth did not start\r\n");
        return 1;
    }
    xil_printf("Ready. Connect to \"Blackboard\" with your phone\r\n");

    while (1) {
        if (!read_line(100)) continue;

        if (strncmp(line, "+BLECONN:", 9) == 0) {
            XGpio_DiscreteWrite(&leds, 1, 1);        // LD0 = a phone is connected
            xil_printf("Connected\r\n");
        } else if (strncmp(line, "+BLEDISCONN:", 12) == 0) {
            XGpio_DiscreteWrite(&leds, 1, 0);
            xil_printf("Disconnected\r\n");
            command("AT+BLEADVSTART");               // become visible again
        } else if (strncmp(line, "+WRITE:", 7) == 0) {
            // +WRITE:0,1,3,,5,hello -> the message starts after the fifth comma
            char *text = line;
            for (int comma = 0; text && comma < 5; comma++) {
                text = strchr(text, ',');
                if (text) text++;
            }
            if (text) do_message(text);
        }
    }
}

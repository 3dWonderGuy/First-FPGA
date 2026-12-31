// Remembers a number after power-off, using the end of the flash chip.
// + and - change it, s saves it.  BTN4 adds one, BTN5 saves.
#include "xqspips.h"
#include "xgpiops.h"
#include "xuartps_hw.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

// The last 256 KB of the 16 MB flash. BOOT.bin sits at the start, far away.
// Do not lower this number: you could erase the program that starts the board.
#define SAVE_ADDRESS 0xFC0000
#define MAGIC        0x5AFE0001u                 // marks "we saved something here"

#define KEYBOARD XPAR_XUARTPS_1_BASEADDR
#define BTN4 50
#define BTN5 51

static XQspiPs flash;
static XGpioPs pins;

// Fills the first 4 bytes: a command and a 3-byte address
static void command(u8 *buffer, u8 code)
{
    buffer[0] = code;
    buffer[1] = (SAVE_ADDRESS >> 16) & 0xFF;
    buffer[2] = (SAVE_ADDRESS >> 8) & 0xFF;
    buffer[3] = SAVE_ADDRESS & 0xFF;
}

static void allow_writing(void)
{
    u8 code = 0x06;                              // needed before every change
    XQspiPs_PolledTransfer(&flash, &code, NULL, 1);
}

// Waits until the chip is done. Returns 0 if it takes too long.
static int wait_until_done(void)
{
    for (int i = 0; i < 5000; i++) {
        u8 send[2] = {0x05, 0}, answer[2];
        XQspiPs_PolledTransfer(&flash, send, answer, 2);
        if ((answer[1] & 1) == 0) return 1;      // bit 0 means busy
        usleep(1000);
    }
    return 0;
}

static void read_flash(u32 *magic, u32 *number)
{
    u8 send[12] = {0}, answer[12];
    command(send, 0x03);                         // read
    XQspiPs_PolledTransfer(&flash, send, answer, 12);
    *magic  = answer[4] | answer[5] << 8 | answer[6] << 16 | (u32)answer[7] << 24;
    *number = answer[8] | answer[9] << 8 | answer[10] << 16 | (u32)answer[11] << 24;
}

// Returns 1 if the number was saved and reads back correctly
static int save(u32 number)
{
    u8 send[12];
    u32 magic, check;

    allow_writing();
    command(send, 0xD8);                         // flash must be erased first
    XQspiPs_PolledTransfer(&flash, send, NULL, 4);
    if (!wait_until_done()) return 0;

    allow_writing();
    command(send, 0x02);                         // write
    for (int i = 0; i < 4; i++) {
        send[4 + i] = (MAGIC >> (8 * i)) & 0xFF;
        send[8 + i] = (number >> (8 * i)) & 0xFF;
    }
    XQspiPs_PolledTransfer(&flash, send, NULL, 12);
    if (!wait_until_done()) return 0;

    read_flash(&magic, &check);
    return magic == MAGIC && check == number;
}

int main(void)
{
    XGpioPs_Config *pin_config = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_BASEADDR);
    XGpioPs_CfgInitialize(&pins, pin_config, pin_config->BaseAddr);
    XGpioPs_SetDirectionPin(&pins, BTN4, 0);
    XGpioPs_SetDirectionPin(&pins, BTN5, 0);

    XQspiPs_Config *config = XQspiPs_LookupConfig(XPAR_XQSPIPS_0_BASEADDR);
    if (config == NULL ||
        XQspiPs_CfgInitialize(&flash, config, config->BaseAddress) != XST_SUCCESS) {
        xil_printf("Flash init failed\r\n");
        return 1;
    }
    XQspiPs_SetOptions(&flash, XQSPIPS_FORCE_SSELECT_OPTION |
                               XQSPIPS_HOLD_B_DRIVE_OPTION);
    XQspiPs_SetClkPrescaler(&flash, XQSPIPS_CLK_PRESCALE_8);
    XQspiPs_SetSlaveSelect(&flash);

    u32 magic, number;
    read_flash(&magic, &number);
    if (magic == MAGIC) {
        xil_printf("\r\nI remember: %d\r\n", number);
    } else {
        number = 0;
        xil_printf("\r\nNothing saved yet. Starting at 0\r\n");
    }
    xil_printf("+ - change, s save (BTN4 adds, BTN5 saves)\r\n");

    int old4 = 0, old5 = 0;
    while (1) {
        char key = 0;
        if (XUartPs_IsReceiveData(KEYBOARD)) key = XUartPs_RecvByte(KEYBOARD);
        int new4 = XGpioPs_ReadPin(&pins, BTN4);
        int new5 = XGpioPs_ReadPin(&pins, BTN5);
        if (new4 && !old4) key = '+';
        if (new5 && !old5) key = 's';
        old4 = new4;
        old5 = new5;

        if (key == '+') xil_printf("%d\r\n", ++number);
        if (key == '-') xil_printf("%d\r\n", --number);
        if (key == 's') xil_printf(save(number) ? "Saved\r\n" : "Save FAILED\r\n");
        usleep(20000);
    }
}

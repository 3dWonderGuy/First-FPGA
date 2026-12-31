// Writes a light show into the memory of the FPGA. The circuit plays it by itself.
// BTN0 to BTN3 choose the show. Needs the starter circuit with the drawing of D4.
#include "xil_io.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "sleep.h"
#include <stdlib.h>

#define SHOW     XPAR_SHOW_DOOR_BASEADDR
#define BUTTONS  (XPAR_GPIO_IN_BASEADDR + 8)
#define PICTURES 64

static unsigned picture(int show, int i)             // which of the ten lights are on in picture i?
{
    int place = i % 18;                              // 0 to 17: nine steps up, nine steps back
    if (place > 9) place = 18 - place;
    switch (show) {
    case 0:  return 1u << place;                     // one light runs up and down
    case 1:  return (2u << place) - 1;               // a bar that grows and shrinks
    case 2:  return i;                               // counts in binary, 0 to 63
    default: return rand() & 0x3FF;                  // sparkles
    }
}

static void write_show(int show)
{
    int wrong = 0;
    for (int i = 0; i < PICTURES; i++) Xil_Out32(SHOW + 4 * i, picture(show, i));
    if (show < 3)                                    // read it back, to be sure
        for (int i = 0; i < PICTURES; i++) wrong += Xil_In32(SHOW + 4 * i) != picture(show, i);
    xil_printf("Show %d written, %d wrong. The FPGA plays it alone now\r\n", show, wrong);
}

int main(void)
{
    int old = 0;
    write_show(0);
    while (1) {
        int now = Xil_In32(BUTTONS) & 0xF;
        for (int b = 0; b < 4; b++)
            if ((now & ~old) >> b & 1) write_show(b);
        old = now;
        usleep(20000);
    }
}

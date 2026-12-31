// Program 2: gravity. BTN0 to BTN3 = flap.
#include "xil_io.h"
#include "xparameters.h"

#define BUTTONS   (XPAR_GPIO_IN_BASEADDR + 8)
#define ORDER     XPAR_GPIO_FLAPPY_BASEADDR
#define ANSWER    (XPAR_GPIO_FLAPPY_BASEADDR + 8)

#define PART     16                                  // we count in sixteenths of a dot
#define BIRD_H   24
#define GROUND   430

static void order(u32 about, u32 value) { Xil_Out32(ORDER, about << 28 | value); }

int main(void)
{
    int bird_y = 200 * PART, speed_y = 0;            // down is plus
    int old_buttons = 0xF;
    u32 picture = Xil_In32(ANSWER);
    order(4, 0);                                     // the ground, and day. Without this it is night

    while (1) {
        while (Xil_In32(ANSWER) == picture) { }
        picture = Xil_In32(ANSWER);

        int buttons = Xil_In32(BUTTONS) & 0xF;
        int pressed = (buttons & ~old_buttons) != 0; // down now, but not in the last picture
        old_buttons = buttons;

        if (pressed) speed_y = -100;                 // a flap: up, however fast it was falling
        speed_y += 6;                                // gravity: a bit faster in each picture
        if (speed_y > 10 * PART) speed_y = 10 * PART;
        bird_y += speed_y;

        if (bird_y < 0) { bird_y = 0; speed_y = 0; }
        if (bird_y > (GROUND - BIRD_H) * PART) { bird_y = (GROUND - BIRD_H) * PART; speed_y = 0; }

        order(0, bird_y / PART);
    }
}

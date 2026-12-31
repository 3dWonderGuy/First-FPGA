// Program 1: put things on the screen. SW0 to SW8 = height of the bird, BTN0 moves the pipe.
#include "xil_io.h"
#include "xparameters.h"

#define SWITCHES  XPAR_GPIO_IN_BASEADDR
#define BUTTONS   (XPAR_GPIO_IN_BASEADDR + 8)
#define ORDER     XPAR_GPIO_FLAPPY_BASEADDR
#define ANSWER    (XPAR_GPIO_FLAPPY_BASEADDR + 8)

// One letter to the FPGA: the top 4 bits say what it is about, the rest is the value
static void order(u32 about, u32 value) { Xil_Out32(ORDER, about << 28 | value); }

int main(void)
{
    int pipe_x = 400;
    u32 picture = Xil_In32(ANSWER);
    order(4, 0);                                     // the ground, and day. Without this it is night

    while (1) {
        while (Xil_In32(ANSWER) == picture) { }      // wait for the next picture
        picture = Xil_In32(ANSWER);

        int bird_y = Xil_In32(SWITCHES) & 0x1FF;
        if (Xil_In32(BUTTONS) & 1) pipe_x -= 3;
        if (pipe_x < -72) pipe_x = 640;

        order(0, bird_y);
        order(1, 130 << 19 | 150 << 10 | (pipe_x + 72));     // height of the gap, its top, left side
    }
}

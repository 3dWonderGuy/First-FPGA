// Program 3: three pipes that come again and again. You cannot crash yet.
#include "xil_io.h"
#include "xparameters.h"
#include <stdlib.h>

#define BUTTONS   (XPAR_GPIO_IN_BASEADDR + 8)
#define ORDER     XPAR_GPIO_FLAPPY_BASEADDR
#define ANSWER    (XPAR_GPIO_FLAPPY_BASEADDR + 8)

#define PART     16
#define BIRD_H   24
#define GROUND   430
#define APART    240                                 // from one pipe to the next

static void order(u32 about, u32 value) { Xil_Out32(ORDER, about << 28 | value); }

typedef struct { int x, top, gap; } pipe;            // x in sixteenths, the others in dots

static pipe pipes[3];
static int  bird_y, speed_y;

static void new_gap(pipe *p)
{
    p->gap = 150;
    p->top = 50 + rand() % (GROUND - 100 - p->gap);  // 50 dots of pipe stay at the top and bottom
}

static void new_game(void)
{
    bird_y = 200 * PART;
    speed_y = 0;
    for (int i = 0; i < 3; i++) {
        pipes[i].x = (700 + i * APART) * PART;       // all start outside, on the right
        new_gap(&pipes[i]);
    }
}

static void fall(void)
{
    speed_y += 6;
    if (speed_y > 10 * PART) speed_y = 10 * PART;
    bird_y += speed_y;
    if (bird_y < 0) { bird_y = 0; speed_y = 0; }
    if (bird_y > (GROUND - BIRD_H) * PART) { bird_y = (GROUND - BIRD_H) * PART; speed_y = 0; }
}

static void draw(void)
{
    order(0, bird_y / PART);
    for (int i = 0; i < 3; i++) {
        int x = pipes[i].x / PART + 72;
        if (x > 1023) x = 1023;                      // there are only 10 bits for it
        order(1 + i, pipes[i].gap << 19 | pipes[i].top << 10 | x);
    }
}

int main(void)
{
    int old_buttons = 0xF;
    u32 picture = Xil_In32(ANSWER);
    new_game();
    order(4, 0);                                     // the ground, and day. Without this it is night

    while (1) {
        while (Xil_In32(ANSWER) == picture) { }
        picture = Xil_In32(ANSWER);

        int buttons = Xil_In32(BUTTONS) & 0xF;
        if (buttons & ~old_buttons) speed_y = -100;
        old_buttons = buttons;
        fall();

        for (int i = 0; i < 3; i++) {
            pipes[i].x -= 48;                        // 48 sixteenths = 3 dots
            if (pipes[i].x <= -72 * PART) {          // gone on the left: back to the end of the row
                pipes[i].x += 3 * APART * PART;
                new_gap(&pipes[i]);
            }
        }
        draw();
    }
}

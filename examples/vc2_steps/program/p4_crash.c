// Program 4: crashes and points. After a crash, press a button for a new game.
#include "xil_io.h"
#include "xparameters.h"
#include <stdlib.h>

#define BUTTONS   (XPAR_GPIO_IN_BASEADDR + 8)
#define ORDER     XPAR_GPIO_FLAPPY_BASEADDR
#define ANSWER    (XPAR_GPIO_FLAPPY_BASEADDR + 8)
#define DISPLAY   XPAR_GPIO_SEG_BASEADDR

#define PART     16
#define BIRD_X   150
#define BIRD_W   34
#define BIRD_H   24
#define GROUND   430
#define PIPE_W   68
#define APART    240                                 // from one pipe to the next

static void order(u32 about, u32 value) { Xil_Out32(ORDER, about << 28 | value); }

typedef struct { int x, top, gap, counted; } pipe;   // x in sixteenths, the others in dots

static pipe pipes[3];
static int  bird_y, speed_y, score;

static void new_gap(pipe *p)
{
    p->gap = 150;
    p->top = 50 + rand() % (GROUND - 100 - p->gap);  // 50 dots of pipe stay at the top and bottom
    p->counted = 0;
}

static void new_game(void)
{
    score = 0;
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
}

// Is the bird on this pipe? We forgive 3 dots on each side, so that it feels fair
static int touches(const pipe *p)
{
    int x = p->x / PART, y = bird_y / PART;
    if (BIRD_X + BIRD_W - 3 <= x || BIRD_X + 3 >= x + PIPE_W) return 0;     // not there yet, or past it
    return y + 3 < p->top || y + BIRD_H - 3 > p->top + p->gap;              // above or below the gap
}

// One step of the game. Gives 1 if the bird has crashed
static int play(int flap)
{
    if (flap) speed_y = -100;
    fall();
    for (int i = 0; i < 3; i++) {
        pipes[i].x -= 48;
        if (pipes[i].x <= -72 * PART) {
            pipes[i].x += 3 * APART * PART;
            new_gap(&pipes[i]);
        }
        if (!pipes[i].counted && pipes[i].x / PART + PIPE_W < BIRD_X) {
            pipes[i].counted = 1;                    // one pipe is only one point
            score++;
        }
        if (touches(&pipes[i])) return 1;
    }
    return bird_y / PART + BIRD_H >= GROUND;
}

static u32 digits(int n)                             // 1234 becomes 0x1234
{
    return n % 10 | n / 10 % 10 << 4 | n / 100 % 10 << 8 | n / 1000 % 10 << 12;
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
    int old_buttons = 0xF, crashed = 0;
    u32 picture = Xil_In32(ANSWER);
    new_game();
    order(4, 0);                                     // the ground, and day. Without this it is night

    while (1) {
        while (Xil_In32(ANSWER) == picture) { }
        picture = Xil_In32(ANSWER);

        int buttons = Xil_In32(BUTTONS) & 0xF;
        int pressed = (buttons & ~old_buttons) != 0;
        old_buttons = buttons;

        if (!crashed)
            crashed = play(pressed);
        else if (pressed) {
            new_game();
            crashed = 0;
        }
        draw();
        Xil_Out32(DISPLAY, digits(score));
    }
}

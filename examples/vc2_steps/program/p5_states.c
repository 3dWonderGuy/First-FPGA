// Program 5: a whole game, with text and three states.
#include "xil_io.h"
#include "xparameters.h"
#include "xiltimer.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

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

static void text(int row, const char *s)             // in the middle of a row. 20 signs fit
{
    char line[21];
    int start = (20 - (int)strlen(s)) / 2;
    memset(line, ' ', 20);
    memcpy(line + start, s, strlen(s));
    for (int i = 0; i < 20; i++) order(5, (u32)(line[i] - 32) << 16 | (row * 20 + i));
}

static void clear_text(void) { for (int row = 0; row < 15; row++) text(row, ""); }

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

enum { READY, PLAYING, OVER };

int main(void)
{
    char line[21];
    int old_buttons = 0xF, state = READY, waited = 0;
    u32 picture = Xil_In32(ANSWER);
    new_game();
    order(4, 0);                                     // the ground, and day. Without this it is night
    clear_text();
    text(3, "FLAPPY BIRD");
    text(12, "PRESS BTN0");

    while (1) {
        while (Xil_In32(ANSWER) == picture) { }
        picture = Xil_In32(ANSWER);

        int buttons = Xil_In32(BUTTONS) & 0xF;
        int pressed = (buttons & ~old_buttons) != 0;
        old_buttons = buttons;
        waited++;

        switch (state) {
        case READY:                                  // nothing moves
            if (pressed) {
                XTime t;
                XTime_GetTime(&t);
                srand((unsigned)t);                  // other pipes in each game
                new_game();
                clear_text();
                speed_y = -100;
                state = PLAYING;
            }
            break;
        case PLAYING:
            if (play(pressed)) {
                clear_text();
                text(3, "GAME OVER");
                snprintf(line, sizeof line, "SCORE %d", score);
                text(5, line);
                waited = 0;
                state = OVER;
            }
            break;
        case OVER:                                   // a short pause, so that a late flap does nothing
            if (waited == 40) text(12, "PRESS BTN0");
            if (waited > 40 && pressed) {
                new_game();
                clear_text();
                text(12, "PRESS BTN0");
                state = READY;
            }
            break;
        }
        draw();
        Xil_Out32(DISPLAY, digits(score));
    }
}

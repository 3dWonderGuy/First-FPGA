// Flappy Bird. The FPGA draws, this program plays by the rules and keeps the best score.
// BTN0 to BTN3 = flap. SW0 up = a robot plays. The best score is saved on the SD card.
// Needs the starter circuit with flappy_picture, and the xilffs library for files.
#include "ff.h"
#include "xil_io.h"
#include "xil_printf.h"
#include "xiltimer.h"
#include "xparameters.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define LEDS      XPAR_GPIO_LED_BASEADDR
#define SWITCHES  XPAR_GPIO_IN_BASEADDR
#define BUTTONS   (XPAR_GPIO_IN_BASEADDR + 8)
#define DISPLAY   XPAR_GPIO_SEG_BASEADDR
#define ORDER     XPAR_GPIO_FLAPPY_BASEADDR
#define ANSWER    (XPAR_GPIO_FLAPPY_BASEADDR + 8)

// ---------- Drawing: orders to the FPGA (see flappy_picture.v) ----------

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

static u32 digits(int n)                             // 1234 becomes 0x1234
{
    return n % 10 | n / 10 % 10 << 4 | n / 100 % 10 << 8 | n / 1000 % 10 << 12;
}

// ---------- The rules ----------

#define PART     16                                  // we count in sixteenths of a dot
#define BIRD_X   150
#define BIRD_W   34
#define BIRD_H   24
#define GROUND   430
#define PIPE_W   68
#define APART    240                                 // from one pipe to the next

typedef struct { int x, top, gap, counted; } pipe;   // x in sixteenths, the others in dots

static pipe pipes[3];
static int  bird_y, speed_y;                         // in sixteenths. Down is plus
static int  score, moved;

static void new_gap(pipe *p, int points)
{
    p->gap = points < 20 ? 150 - 2 * points : 110;   // tighter and tighter
    p->top = 50 + rand() % (GROUND - 100 - p->gap);
    p->counted = 0;
}

static void new_game(void)
{
    score = 0;
    bird_y = 200 * PART;
    speed_y = 0;
    for (int i = 0; i < 3; i++) {
        pipes[i].x = (700 + i * APART) * PART;
        new_gap(&pipes[i], i);
    }
}

static int touches(const pipe *p)                    // 3 dots less on each side: be fair
{
    int x = p->x / PART, y = bird_y / PART;
    if (BIRD_X + BIRD_W - 3 <= x || BIRD_X + 3 >= x + PIPE_W) return 0;
    return y + 3 < p->top || y + BIRD_H - 3 > p->top + p->gap;
}

static void fall(void)
{
    speed_y += 6;                                    // gravity: a bit faster in each picture
    if (speed_y > 10 * PART) speed_y = 10 * PART;
    bird_y += speed_y;
    if (bird_y < 0) { bird_y = 0; speed_y = 0; }
}

// One step of the game. Gives 1 if the bird has crashed
static int play(int flap)
{
    int speed = 48 + (score < 32 ? score : 32);      // 3 dots in each picture, later 5
    if (flap) speed_y = -100;
    fall();
    moved += speed;

    for (int i = 0; i < 3; i++) {
        pipes[i].x -= speed;
        if (pipes[i].x <= -72 * PART) {              // gone on the left: comes back on the right
            pipes[i].x += 3 * APART * PART;
            new_gap(&pipes[i], score + 2);
        }
        if (!pipes[i].counted && pipes[i].x / PART + PIPE_W < BIRD_X) {
            pipes[i].counted = 1;
            score++;
        }
        if (touches(&pipes[i])) return 1;
    }
    return bird_y / PART + BIRD_H >= GROUND;
}

// The robot: look at the next pipe, and flap when the bird gets near its lower end
static int robot(void)
{
    const pipe *next = NULL;
    for (int i = 0; i < 3; i++)
        if (pipes[i].x / PART + PIPE_W > BIRD_X && (next == NULL || pipes[i].x < next->x)) next = &pipes[i];
    return bird_y / PART + BIRD_H > next->top + next->gap - 22;
}

// ---------- The best score, in a file on the card ----------

static FATFS card;
static int card_ok = 0;

static int load_best(void)
{
    FIL f;
    UINT n = 0;
    char s[16] = "";
    card_ok = f_mount(&card, "0:/", 1) == FR_OK;
    if (!card_ok || f_open(&f, "0:/FLAPPY.TXT", FA_READ) != FR_OK) return 0;
    if (f_read(&f, s, sizeof s - 1, &n) != FR_OK) n = 0;
    f_close(&f);
    s[n] = 0;
    int best = atoi(s);
    return best < 0 || best > 9999 ? 0 : best;
}

static int save_best(int best)
{
    FIL f;
    UINT n = 0;
    char s[16];
    if (!card_ok || f_open(&f, "0:/FLAPPY.TXT", FA_CREATE_ALWAYS | FA_WRITE) != FR_OK) return 0;
    snprintf(s, sizeof s, "%d\r\n", best);
    int ok = f_write(&f, s, strlen(s), &n) == FR_OK && n == strlen(s);
    return f_close(&f) == FR_OK && ok;
}

// ---------- The game ----------

enum { READY, PLAYING, FALLING, OVER };

int main(void)
{
    char line[21];
    int state = READY, waited = 0, old_buttons = 0xF, shown = -1, robot_game = 0;
    u32 picture = Xil_In32(ANSWER);

    if (picture >> 16 != 0xF1AB) {
        xil_printf("Wrong circuit: flappy_picture is not there\r\n");
        return 1;
    }
    int best = load_best();
    xil_printf("\r\nFlappy Bird. Best score %d. SD card: %s\r\n", best, card_ok ? "ok" : "not found");
    new_game();
    clear_text();
    text(3, "FLAPPY BIRD");
    text(12, "PRESS BTN0");

    while (1) {
        // Wait until the FPGA has finished a picture. This makes 60 steps a second
        while (Xil_In32(ANSWER) == picture) { }
        picture = Xil_In32(ANSWER);

        int buttons = Xil_In32(BUTTONS) & 0xF;
        int pressed = (buttons & ~old_buttons) != 0;
        int robot_on = Xil_In32(SWITCHES) & 1;
        old_buttons = buttons;
        waited++;

        switch (state) {
        case READY:
            bird_y = (200 + abs(waited % 32 - 16) / 2) * PART;       // hover up and down
            moved += 48;
            if (pressed || (robot_on && waited > 60)) {
                XTime t;
                XTime_GetTime(&t);
                srand((unsigned)t);                  // nobody presses at exactly the same moment
                new_game();
                clear_text();
                speed_y = -100;
                robot_game = 0;
                state = PLAYING;
            }
            break;
        case PLAYING:
            if (robot_on) robot_game = 1;            // the robot's points do not count
            if (play(robot_on ? robot() : pressed)) {
                state = FALLING;
                speed_y = -60;
            }
            break;
        case FALLING:
            fall();
            if (bird_y / PART + BIRD_H < GROUND) break;
            bird_y = (GROUND - BIRD_H) * PART;
            clear_text();
            text(3, "GAME OVER");
            snprintf(line, sizeof line, "SCORE %d", score);
            text(5, line);
            if (robot_game)
                text(9, "ROBOT");
            else if (score > best) {
                best = score;
                text(9, save_best(best) ? "NEW BEST!" : "NOT SAVED");
            }
            snprintf(line, sizeof line, "BEST %d", best);
            text(7, line);
            xil_printf("Score %d, best %d%s\r\n", score, best, robot_game ? " (robot)" : "");
            picture = Xil_In32(ANSWER);              // saving takes longer than one picture
            old_buttons = 0xF;
            waited = 0;
            state = OVER;
            break;
        case OVER:
            if (waited == 40) text(12, "PRESS BTN0");
            if (waited > 40 && (pressed || (robot_on && waited > 180))) {
                new_game();
                clear_text();
                text(12, "PRESS BTN0");
                waited = 0;
                state = READY;
            }
            break;
        }

        if (state == PLAYING && score != shown) {
            snprintf(line, sizeof line, "%d", score);
            text(1, line);
        }
        shown = state == PLAYING ? score : -1;

        // Tell the FPGA where everything is
        int wing = state == PLAYING || state == READY ? waited / 5 % 3 : 1;
        order(0, wing << 9 | bird_y / PART);
        for (int i = 0; i < 3; i++) {
            int x = pipes[i].x / PART + 72;
            order(1 + i, pipes[i].gap << 19 | pipes[i].top << 10 | (x > 1023 ? 1023 : x));
        }
        order(4, (score / 10 % 2) << 8 | (moved / PART & 31));       // night after every 10 points
        Xil_Out32(DISPLAY, digits(score));
        Xil_Out32(LEDS, 1u << state);
    }
}

// A small keyboard for the headphone output.
// SW0 to SW7 = the notes C D E F G A B C. The lowest switch that is up wins.
// BTN0 = play a tune. BTN1 = quieter, BTN2 = louder.
// The display shows the pitch in waves per second (hertz).
// Needs the headphone circuit.
#include "xgpio.h"
#include "xparameters.h"
#include "xil_printf.h"
#include "sleep.h"

static XGpio leds, inputs, display, tone;
static int volume = 16;                      // 0 to 64. Start soft: headphones are close to your ears

// Pitches in tenths of a hertz
static const int notes[8] = {2616, 2937, 3296, 3492, 3920, 4400, 4939, 5233};

// Ode to Joy, by Beethoven: note number, length in eighths of a second
static const u8 tune[][2] = {
    {2,4},{2,4},{3,4},{4,4}, {4,4},{3,4},{2,4},{1,4}, {0,4},{0,4},{1,4},{2,4}, {2,6},{1,2},{1,8},
    {2,4},{2,4},{3,4},{4,4}, {4,4},{3,4},{2,4},{1,4}, {0,4},{0,4},{1,4},{2,4}, {1,6},{0,2},{0,8},
};
#define TUNE_LENGTH (sizeof tune / sizeof tune[0])

static u32 last_pitch = 0;

// The circuit takes 97656.25 steps a second, and 16777216 is once around the wave
static void play(int note)
{
    last_pitch = (u32)((u64)notes[note] * 16777216 * 4 / (10 * 390625));
    XGpio_DiscreteWrite(&tone, 1, (u32)volume << 20 | last_pitch);
    XGpio_DiscreteWrite(&leds, 1, 1u << note);

    int hertz = (notes[note] + 5) / 10;
    XGpio_DiscreteWrite(&display, 1, 1u << 23 |              // leftmost digit off
                        (hertz / 100) << 8 | (hertz / 10 % 10) << 4 | hertz % 10);
}

// Keep the pitch and turn only the volume down, so the wave ends softly
static void stop(void)
{
    XGpio_DiscreteWrite(&tone, 1, last_pitch);
    XGpio_DiscreteWrite(&leds, 1, 0);
    XGpio_DiscreteWrite(&display, 1, 0xF00000);              // all digits off
}

static u32 buttons(void) { return XGpio_DiscreteRead(&inputs, 2) & 0xF; }

static void play_tune(void)
{
    xil_printf("Playing the tune. BTN3 = stop\r\n");
    for (unsigned i = 0; i < TUNE_LENGTH; i++) {
        play(tune[i][0]);
        usleep(tune[i][1] * 125000 - 60000);
        stop();                              // a short gap, or equal notes melt together
        usleep(60000);
        if (buttons() & 8) break;
    }
}

// Let the circuit count its own waves for one second. No headphones needed.
static void check(void)
{
    volume = 0;
    for (int n = 0; n < 8; n++) {
        play(n);
        u32 before = XGpio_DiscreteRead(&tone, 2);
        sleep(1);
        u32 waves = (XGpio_DiscreteRead(&tone, 2) - before) & 0xFFFF;
        xil_printf("Note %d: want %d.%d, counted %d waves in a second\r\n",
                   n, notes[n] / 10, notes[n] % 10, waves);
    }
    volume = 16;
    stop();
}

int main(void)
{
    XGpio_Initialize(&leds, XPAR_GPIO_LED_BASEADDR);
    XGpio_Initialize(&inputs, XPAR_GPIO_IN_BASEADDR);
    XGpio_Initialize(&display, XPAR_GPIO_SEG_BASEADDR);
    XGpio_Initialize(&tone, XPAR_GPIO_TONE_BASEADDR);

    xil_printf("\r\nMusic. Checking the notes without sound\r\n");
    check();
    xil_printf("Ready. SW0 to SW7 = notes, BTN0 = tune\r\n");

    u32 old_buttons = 0;
    int old_note = -1;
    while (1) {
        u32 now = buttons(), pressed = now & ~old_buttons;
        old_buttons = now;
        int changed = 0;
        if (pressed & 1) { play_tune(); old_note = -1; }
        if ((pressed & 2) && volume > 4)  { volume -= 4; changed = 1; }
        if ((pressed & 4) && volume < 64) { volume += 4; changed = 1; }
        if (changed) xil_printf("Volume %d\r\n", volume);

        u32 switches = XGpio_DiscreteRead(&inputs, 1);
        int note = -1;
        for (int n = 7; n >= 0; n--)
            if (switches >> n & 1) note = n;
        if (note != old_note || changed) {
            if (note >= 0) play(note); else stop();
            old_note = note;
        }
        usleep(10000);
    }
}

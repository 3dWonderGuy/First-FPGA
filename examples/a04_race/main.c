// A race: who turns a number into decimal digits faster, assembly or the C compiler?
// The switches are the number. BTN0 to BTN3 choose who runs. The display shows the ticks.
// Needs the starter circuit.
#include "xil_io.h"
#include "xil_printf.h"
#include "sleep.h"

#define LEDS      0x41200000
#define SWITCHES  0x41210000
#define BUTTONS   0x41210008
#define DISPLAY   0x41220000

// From digits.S. The compiler only needs to know that they exist
u32 digits_simple(u32 n);
u32 digits_clever(u32 n);

// The same C code twice. Only the order to the compiler is different
__attribute__((noinline, optimize("O0"))) u32 digits_c_plain(u32 n)
{
    u32 out = 0;
    int shift = 0;
    do {
        out |= (n % 10) << shift;
        n /= 10;
        shift += 4;
    } while (n != 0);
    return out;
}

__attribute__((noinline, optimize("O2"))) u32 digits_c_fast(u32 n)
{
    u32 out = 0;
    int shift = 0;
    do {
        out |= (n % 10) << shift;
        n /= 10;
        shift += 4;
    } while (n != 0);
    return out;
}

__attribute__((noinline)) u32 nothing(u32 n) { return n; }

typedef u32 (*runner)(u32);
static const runner runners[4] = {digits_simple, digits_c_plain, digits_c_fast, digits_clever};
static const char *names[4]    = {"simple assembly", "C, not optimized", "C, optimized", "clever assembly"};
volatile int choice = 0;

// The processor counts its own ticks. This reads the counter
static inline u32 ticks(void)
{
    u32 t;
    __asm__ volatile("isb\n mrc p15, 0, %0, c9, c13, 0" : "=r"(t));
    return t;
}

// Run it 20 times and take the best time. The first runs are slower,
// because the program must first come from the big memory into the fast one
__attribute__((noinline, optimize("O2"))) static u32 best_time(runner f, u32 n)
{
    u32 best = 0xFFFFFFFF;
    for (int i = 0; i < 20; i++) {
        u32 start = ticks();
        f(n);
        u32 time = ticks() - start;
        if (time < best) best = time;
    }
    return best;
}

static u32 race(runner f, u32 n)
{
    return best_time(f, n) - best_time(nothing, n);   // without the time for measuring
}

int main(void)
{
    __asm__ volatile("mcr p15, 0, %0, c9, c12, 0" : : "r"(5));           // start the tick counter
    __asm__ volatile("mcr p15, 0, %0, c9, c12, 1" : : "r"(0x80000000));

    xil_printf("\r\nTicks for the number 4095:\r\n");
    for (int i = 0; i < 4; i++)
        xil_printf("  BTN%d %d  %s\r\n", i, (int)race(runners[i], 4095), names[i]);

    while (1) {
        u32 buttons = Xil_In32(BUTTONS);
        for (int i = 0; i < 4; i++)
            if (buttons & (1 << i)) choice = i;

        u32 time = race(runners[choice], Xil_In32(SWITCHES) & 0xFFF);
        Xil_Out32(LEDS, 1 << choice);
        Xil_Out32(DISPLAY, digits_clever(time > 9999 ? 9999 : time));
        usleep(20000);
    }
}

// The FPGA joins the race. The job: add up all digits of all numbers from 0 to 65535.
// BTN0 = C, BTN1 = the FPGA with 1 worker, BTN2 = the FPGA with 16 workers.
// The display shows the time in microseconds.
// Needs the starter circuit with the digit factory.
#include "xil_io.h"
#include "xil_printf.h"
#include "xparameters.h"
#include "sleep.h"

#define LEDS      XPAR_GPIO_LED_BASEADDR
#define BUTTONS   (XPAR_GPIO_IN_BASEADDR + 8)
#define DISPLAY   XPAR_GPIO_SEG_BASEADDR
#define ORDER     XPAR_GPIO_FACTORY_BASEADDR         // what we want from the factory
#define ANSWER    (XPAR_GPIO_FACTORY_BASEADDR + 8)

#define GO             0x80000000
#define MANY_WORKERS   0x00010000
#define SHOW_SUM       0x10000000
#define SHOW_FINISHED  0x20000000

#define TICKS_PER_US   667                           // the processor runs at 667 MHz

static inline u32 ticks(void)
{
    u32 t;
    __asm__ volatile("isb\n mrc p15, 0, %0, c9, c13, 0" : "=r"(t));
    return t;
}

// One number into digits: 1234 becomes 0x1234
__attribute__((noinline, optimize("O2"))) u32 digits_c(u32 n)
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

// The same with the circuit: send the number, fetch the answer
__attribute__((noinline, optimize("O2"))) u32 digits_fpga(u32 n)
{
    Xil_Out32(ORDER, n);
    return Xil_In32(ANSWER);
}

// The big job in C, as fast as the compiler can make it
__attribute__((noinline, optimize("O2"))) u32 job_c(void)
{
    u32 sum = 0;
    for (u32 number = 0; number < 65536; number++)
        for (u32 n = number; n != 0; n /= 10)
            sum += n % 10;
    return sum;
}

// The big job in the FPGA: one order, then wait for the result
__attribute__((noinline, optimize("O2"))) u32 job_fpga(u32 workers)
{
    Xil_Out32(ORDER, 0);                             // take back the old order
    Xil_Out32(ORDER, GO | workers | SHOW_FINISHED);
    Xil_In32(ANSWER);                                // the first answer may still be the old one
    while (Xil_In32(ANSWER) == 0) { }
    Xil_Out32(ORDER, GO | workers | SHOW_SUM);
    return Xil_In32(ANSWER);
}

static u32 result;

static u32 run(int who)                              // gives the time in ticks
{
    u32 start = ticks();
    if (who == 0)      result = job_c();
    else if (who == 1) result = job_fpga(0);
    else               result = job_fpga(MANY_WORKERS);
    return ticks() - start;
}

static u32 one_number(u32 (*f)(u32))                 // the best of 20 runs
{
    u32 best = 0xFFFFFFFF;
    for (int i = 0; i < 20; i++) {
        u32 start = ticks();
        result = f(4095);
        u32 time = ticks() - start;
        if (time < best) best = time;
    }
    return best;
}

int main(void)
{
    static const char *names[3] = {"C", "FPGA, 1 worker", "FPGA, 16 workers"};
    int choice = 0;

    __asm__ volatile("mcr p15, 0, %0, c9, c12, 0" : : "r"(5));           // start the tick counter
    __asm__ volatile("mcr p15, 0, %0, c9, c12, 1" : : "r"(0x80000000));

    u32 t = one_number(digits_c);
    xil_printf("\r\nOne number:   C            %d ticks, answer %x\r\n", (int)t, (unsigned)result);
    t = one_number(digits_fpga);
    xil_printf("              FPGA         %d ticks, answer %x\r\n", (int)t, (unsigned)result);
    for (int i = 0; i < 3; i++) {
        t = run(i);
        xil_printf("The big job:  %d microseconds, sum %d  %s\r\n", (int)(t / TICKS_PER_US), (int)result, names[i]);
    }

    while (1) {
        u32 buttons = Xil_In32(BUTTONS);
        for (int i = 0; i < 3; i++)
            if (buttons & (1 << i)) choice = i;

        u32 us = run(choice) / TICKS_PER_US;
        Xil_Out32(LEDS, 1 << choice);
        Xil_Out32(DISPLAY, digits_c(us > 9999 ? 9999 : us));
        usleep(20000);
    }
}

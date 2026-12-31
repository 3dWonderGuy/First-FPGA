@ The smallest program: turns LD0 on, and stops.
        .syntax unified
        .arm
        .text
        .global main
main:
        ldr     r0, =0x41200000     @ where the LEDs are
        mov     r1, #1              @ only LD0
        str     r1, [r0]
stop:
        b       stop

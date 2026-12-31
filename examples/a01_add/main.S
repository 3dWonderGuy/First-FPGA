@ Adds two numbers from the switches and shows the sum on the LEDs.
@ SW0-SW3 are the first number, SW4-SW7 the second one.
@ Needs the starter circuit.

        .syntax unified
        .arm

        .equ    LEDS,     0x41200000    @ one bit for each LED
        .equ    SWITCHES, 0x41210000    @ one bit for each switch

        .text
        .global main
main:
        ldr     r4, =SWITCHES           @ r4 = where the switches are
        ldr     r5, =LEDS               @ r5 = where the LEDs are

loop:
        ldr     r0, [r4]                @ read all switches into r0
        and     r1, r0, #0b1111         @ r1 = only SW0-SW3: the first number
        lsr     r2, r0, #4              @ r2 = everything moved 4 places to the right
        and     r2, r2, #0b1111         @ r2 = only SW4-SW7: the second number
        add     r3, r1, r2              @ r3 = the sum
        str     r3, [r5]                @ show it on the LEDs
        b       loop                    @ again, for ever

@ Six LEDs from ARM assembly. LD0, LD2, LD4 swap with LD1, LD3, LD5.
@ Uses the ten-LED circuit (leds.xsa): writing a number to address
@ 0x41200000 turns the LEDs on or off, one bit per LED.

        .syntax unified
        .arm

        .equ    LED_ADDR,  0x41200000
        .equ    PATTERN_A, 0b010101        @ LD0, LD2, LD4
        .equ    PATTERN_B, 0b101010        @ LD1, LD3, LD5
        .equ    WAIT_US,   500000          @ microseconds: 0.5 s

        .text
        .global main
main:
        push    {r4, r5, r6, lr}
        ldr     r4, =LED_ADDR              @ r4 = where the LEDs are
        mov     r5, #0                     @ r5 = round counter
        str     r5, [r4, #4]               @ direction register: 0 = outputs

loop:
        mov     r0, #PATTERN_A
        str     r0, [r4]                   @ show pattern A
        ldr     r0, =WAIT_US
        bl      usleep                     @ wait

        mov     r0, #PATTERN_B
        str     r0, [r4]                   @ show pattern B
        ldr     r0, =WAIT_US
        bl      usleep                     @ wait

        add     r5, r5, #1                 @ count the round
        ldr     r0, =message
        mov     r1, r5
        bl      xil_printf                 @ print it over USB
        b       loop                       @ do it all again

        .section .rodata
message:
        .asciz  "asm6 %d\r\n"

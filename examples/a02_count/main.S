@ Counts how often you press BTN0, on the number display. BTN1 goes back to zero.
@ Needs the starter circuit.

        .syntax unified
        .arm

        .equ    BUTTONS, 0x41210008     @ bit 0 is BTN0, bit 1 is BTN1
        .equ    DISPLAY, 0x41220000     @ four bits for each digit
        .equ    ROUNDS,  10000000       @ how long to wait: 15 milliseconds

        .text
        .global main
main:
        ldr     r4, =BUTTONS            @ r4 = where the buttons are
        ldr     r5, =DISPLAY            @ r5 = where the display is
        mov     r6, #0                  @ r6 = the count
        mov     r7, #0                  @ r7 = the buttons as they were last time

loop:
        str     r6, [r5]                @ show the count

        ldr     r0, =ROUNDS             @ wait, so that bounces are over
wait:
        subs    r0, r0, #1              @ one less, and remember if it is zero now
        bne     wait                    @ not zero: again

        ldr     r0, [r4]                @ r0 = the buttons now
        bic     r1, r0, r7              @ r1 = down now, but not last time
        mov     r7, r0                  @ now becomes last time

        tst     r1, #0b10               @ is it BTN1?
        beq     no_reset                @ no: skip the next line
        mov     r6, #0
no_reset:
        tst     r1, #0b01               @ is it BTN0?
        beq     loop                    @ no: nothing to do

        add     r6, r6, #1              @ one more

        @ The display shows 9 + 1 as A. If a digit is A, make it 0 and carry 1:
        @ adding 6 does both, because A + 6 = 10 in hexadecimal
        mov     r1, #0xA                @ what we look for
        mov     r2, #0xF                @ the digit we look at
        mov     r3, #6                  @ what we add
carry:
        and     r0, r6, r2              @ take out this digit
        cmp     r0, r1                  @ is it A?
        bne     done                    @ no: finished
        add     r6, r6, r3
        lsl     r1, r1, #4              @ the same for the next digit to the left
        lsl     r2, r2, #4
        lsl     r3, r3, #4
        b       carry
done:
        bic     r6, r6, #0x10000        @ after 9999 comes 0000
        b       loop

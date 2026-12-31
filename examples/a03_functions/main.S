@ All twelve switches are one number, 0 to 4095. It appears in decimal on the
@ display and on the computer. Needs the starter circuit.

        .syntax unified
        .arm

        .equ    SWITCHES, 0x41210000
        .equ    DISPLAY,  0x41220000

        .text
        .global main
main:
        ldr     r4, =SWITCHES
        ldr     r5, =DISPLAY
        mvn     r6, #0                  @ r6 = the old number. All ones: no switches look like that

loop:
        ldr     r0, =20000              @ wait 20,000 microseconds
        bl      usleep                  @ a function from the C library

        ldr     r0, [r4]                @ the number now
        cmp     r0, r6                  @ still the same?
        beq     loop
        mov     r6, r0                  @ remember it

        bl      to_digits               @ our own function: r0 goes in, r0 comes out
        str     r0, [r5]

        ldr     r0, =message            @ xil_printf(message, number)
        mov     r1, r6
        bl      xil_printf
        b       loop


@ to_digits: gives each decimal digit its own four bits. 1234 becomes 0x1234.
@ in:  r0 = a number, 0 to 9999
@ out: r0 = the digits
to_digits:
        push    {r4, r5, r6, lr}        @ keep what the caller still needs
        mov     r4, #0                  @ r4 = the result so far
        mov     r5, #0                  @ r5 = how far to the left the next digit goes
next_digit:
        bl      divide_by_ten           @ r0 = the rest of the number, r1 = its last digit
        orr     r4, r4, r1, lsl r5      @ put the digit into its place
        add     r5, r5, #4
        cmp     r0, #0                  @ anything left?
        bne     next_digit
        mov     r0, r4                  @ the answer goes into r0
        pop     {r4, r5, r6, pc}        @ give everything back, and return


@ divide_by_ten: this processor cannot divide, so count how often 10 fits.
@ in:  r0 = a number
@ out: r0 = the number / 10, r1 = what is left over
divide_by_ten:
        mov     r1, r0
        mov     r0, #0
again:
        cmp     r1, #10
        blo     finished                @ lower than 10: done
        sub     r1, r1, #10
        add     r0, r0, #1
        b       again
finished:
        bx      lr                      @ return


        .section .rodata
message:
        .asciz  "The switches say %d\r\n"

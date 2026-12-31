@ Two ways to give each decimal digit its own four bits. 1234 becomes 0x1234.
@ in: r0 = a number, 0 to 9999    out: r0 = the digits

        .syntax unified
        .arm
        .text
        .global digits_simple
        .global digits_clever

@ 1. The one from A3: count how often 10 fits
digits_simple:
        push    {r4, r5, r6, lr}
        mov     r4, #0
        mov     r5, #0
next_digit:
        bl      divide_by_ten
        orr     r4, r4, r1, lsl r5
        add     r5, r5, #4
        cmp     r0, #0
        bne     next_digit
        mov     r0, r4
        pop     {r4, r5, r6, pc}

divide_by_ten:
        mov     r1, r0
        mov     r0, #0
again:
        cmp     r1, #10
        blo     finished
        sub     r1, r1, #10
        add     r0, r0, #1
        b       again
finished:
        bx      lr


@ 2. The trick I learned from the compiler: multiply instead of dividing.
@ 0xCCCCCCCD is 8/10 of 2^32. So the upper half of the product is number * 8 / 10
digits_clever:
        push    {r4, r5}
        ldr     r3, =0xCCCCCCCD
        mov     r2, #0                  @ r2 = the result so far
        mov     r12, #0                 @ r12 = how far to the left
one_digit:
        umull   r4, r1, r0, r3          @ r1 = upper half of r0 * r3, r4 = lower half
        lsr     r1, r1, #3              @ divided by 8: r1 = number / 10
        add     r5, r1, r1, lsl #2      @ r5 = r1 * 5
        sub     r0, r0, r5, lsl #1      @ r0 = number - r1 * 10: the last digit
        orr     r2, r2, r0, lsl r12
        add     r12, r12, #4
        movs    r0, r1                  @ go on with the rest. Is it zero?
        bne     one_digit
        mov     r0, r2
        pop     {r4, r5}
        bx      lr

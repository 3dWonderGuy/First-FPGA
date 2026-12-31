// Tries all 256 pairs of numbers on the drawn four-bit adder.
`timescale 1ns / 1ps
module adder4_test;
    reg  [3:0] a, b;
    wire [4:0] sum;
    system_wrapper drawing (.a(a), .b(b), .sum(sum));

    integer i, wrong = 0;
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            {a, b} = i;
            #10;
            if (sum !== a + b) wrong = wrong + 1;
            if (i == 8'h35 || i == 8'h9A || i == 8'hFF) $display("%0d + %0d = %0d", a, b, sum);
        end
        $display("%0d sums tried, %0d wrong", i, wrong);
        $finish;
    end
endmodule

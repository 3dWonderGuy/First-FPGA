// Tries every sum from 0 + 0 to 15 + 15.
`timescale 1ns / 1ps
module adder4_test;
    reg  [3:0] a, b;
    wire [4:0] sum;
    integer i, j, wrong = 0;

    adder4 my_circuit (.a(a), .b(b), .sum(sum));

    initial begin
        for (i = 0; i < 16; i = i + 1)
            for (j = 0; j < 16; j = j + 1) begin
                a = i;
                b = j;
                #10;
                if (sum !== i + j) begin
                    wrong = wrong + 1;
                    $display("%0d + %0d gave %0d", a, b, sum);
                end
            end
        $display("Tried 256 sums, %0d wrong", wrong);
        $finish;
    end
endmodule

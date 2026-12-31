// Tries all eight positions of the three switches on the drawn adder.
`timescale 1ns / 1ps
module adder_test;
    reg a, b, carry_in;
    wire sum, carry_out;
    system_wrapper drawing (.a(a), .b(b), .carry_in(carry_in), .sum(sum), .carry_out(carry_out));

    integer i, wrong = 0;
    initial begin
        $display("a b carry_in | carry_out sum");
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, carry_in} = i;
            #10;
            $display("%b %b    %b     |     %b      %b", a, b, carry_in, carry_out, sum);
            if ({carry_out, sum} !== a + b + carry_in) wrong = wrong + 1;
        end
        $display("%0d wrong", wrong);
        $finish;
    end
endmodule

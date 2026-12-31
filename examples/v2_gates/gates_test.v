// Tries all four switch positions and prints a truth table.
`timescale 1ns / 1ps
module gates_test;
    reg  a, b;
    wire [6:0] led;
    reg  [6:0] want;
    integer i, wrong = 0;

    gates my_circuit (.a(a), .b(b), .led(led));

    initial begin
        $display("b a | AND OR XOR NOT NAND NOR XNOR");
        for (i = 0; i < 4; i = i + 1) begin
            {b, a} = i;
            #10;
            $display("%b %b |  %b   %b   %b   %b   %b    %b   %b", b, a,
                     led[0], led[1], led[2], led[3], led[4], led[5], led[6]);
            // The right answers, written by hand: XNOR NOR NAND NOT XOR OR AND
            case (i)
                0: want = 7'b1111000;
                1: want = 7'b0010110;
                2: want = 7'b0011110;
                3: want = 7'b1000011;
            endcase
            if (led !== want) wrong = wrong + 1;
        end
        $display("%0d wrong", wrong);
        $finish;
    end
endmodule

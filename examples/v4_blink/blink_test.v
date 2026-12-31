// Checks the light with a very short wait: 5 ticks instead of 50 million.
`timescale 1ns / 1ps
module blink_test;
    reg clk = 0;
    wire slow;
    wire [3:0] fast;
    integer n, wrong = 0;

    blink #(.HALF(5)) my_circuit (.clk(clk), .slow(slow), .fast(fast));

    always #5 clk = ~clk;            // 5 ns low, 5 ns high: 100 MHz

    initial begin
        for (n = 1; n <= 1000; n = n + 1) begin
            @(posedge clk);
            #1;                      // look just after the tick
            if (slow !== (n / 5) % 2) wrong = wrong + 1;
        end
        $display("Checked 1000 ticks, %0d wrong", wrong);
        $finish;
    end
endmodule

// Runs the drawn clock for more than one hour, with very short seconds of 10 ticks.
`timescale 1ns / 1ps
module clock_test;
    reg clk = 0, reset = 0, pause = 0;
    always #5 clk = ~clk;
    system_wrapper drawing (.clk(clk), .reset(reset), .pause(pause), .an(), .seg(), .dp());
    wire [15:0] now = drawing.system_i.display.digits;

    integer s, wrong = 0;
    reg [15:0] want;
    initial begin
        reset = 1; repeat (20) @(negedge clk); reset = 0;
        for (s = 0; s < 3700; s = s + 1) begin
            want[3:0]   = s % 10;
            want[7:4]   = s / 10 % 6;
            want[11:8]  = s / 60 % 10;
            want[15:12] = s / 600 % 6;
            if (now !== want) wrong = wrong + 1;
            if (s == 59 || s == 60 || s == 3599 || s == 3600) $display("after %0d seconds: %h", s, now);
            if (s % 7 == 3) begin           // stop the clock at every possible moment
                repeat (s % 10) @(negedge clk);
                pause = 1; repeat (25) @(negedge clk); pause = 0;
                repeat (10 - s % 10) @(negedge clk);
            end else
                repeat (10) @(negedge clk);
        end
        reset = 1; repeat (2) @(negedge clk);
        if (now !== 0) wrong = wrong + 1;
        $display("%0d wrong", wrong);
        $finish;
    end
endmodule

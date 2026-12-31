// Compares every number with normal division, then the big job with 1 and with 16 workers.
`timescale 1ns / 1ps
module factory_test;
    reg clk = 0;
    reg  [31:0] control = 0;
    wire [31:0] answer;
    reg  [15:0] number = 0;
    wire [19:0] out;
    integer n, want = 0, wrong = 0, round, ticks;

    digits my_digits (.number(number), .out(out));
    digit_factory my_factory (.clk(clk), .control(control), .answer(answer));
    always #5 clk = ~clk;

    initial begin
        for (n = 0; n < 65536; n = n + 1) begin
            number = n; #0.01;
            if (out[3:0] != n % 10 || out[7:4] != n / 10 % 10 || out[11:8] != n / 100 % 10
                || out[15:12] != n / 1000 % 10 || out[19:16] != n / 10000) wrong = wrong + 1;
            want = want + n % 10 + n / 10 % 10 + n / 100 % 10 + n / 1000 % 10 + n / 10000;
        end
        $display("65536 numbers, %0d wrong. The sum of all digits is %0d", wrong, want);

        for (round = 0; round < 4; round = round + 1) begin   // 1 worker, 16, 1, 16
            @(negedge clk) control = {1'b1, 1'b0, 2'd2, 11'd0, round[0], 16'd0};
            ticks = 0;
            repeat (3) begin @(negedge clk); ticks = ticks + 1; end
            while (answer != 1) begin @(negedge clk); ticks = ticks + 1; end
            control[29:28] = 1;
            repeat (2) @(negedge clk);
            if (answer != want) wrong = wrong + 1;
            $display("%0d workers: %0d in %0d ticks", round[0] ? 16 : 1, answer, ticks);
            control = 0;
            repeat (5) @(negedge clk);
        end
        control = 4095; repeat (2) @(negedge clk);
        if (answer != 32'h4095) wrong = wrong + 1;
        $display("%0d wrong", wrong);
        $finish;
    end
endmodule

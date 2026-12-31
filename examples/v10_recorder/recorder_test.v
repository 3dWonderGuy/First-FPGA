// Records random patterns, plays them back, and compares every sample.
`timescale 1ns / 1ps
module recorder_test;
    localparam MS = 20, FAST = 8, N = 256;           // small numbers for a short test
    reg clk = 0, tap = 0, play = 0, sw = 0;
    wire light, recording, playing, dp;
    wire [3:0] an;
    wire [6:0] seg;
    reg pattern [0:N-1];
    integer round, k, step, changes, wrong = 0;

    recorder #(.MS(MS), .FAST(FAST), .STEADY(30), .TURN(10), .BITS(8)) my_circuit
        (.clk(clk), .btn_tap(tap), .btn_play(play), .sw_fast(sw), .light(light),
         .recording(recording), .playing(playing), .an(an), .seg(seg), .dp(dp));

    always #5 clk = ~clk;
    task ticks(input integer n); repeat (n) @(negedge clk); endtask

    initial begin
        ticks(100);
        for (round = 0; round < 10; round = round + 1) begin
            sw = round % 2;                          // slow, fast, slow, fast ...
            step = sw ? FAST : MS;
            ticks(100);

            pattern[0] = 1;                          // it starts with a press
            changes = 0;
            for (k = 1; k < N; k = k + 1) begin
                pattern[k] = ($urandom % 5 == 0) ? ~pattern[k-1] : pattern[k-1];
                if (pattern[k] != pattern[k-1]) changes = changes + 1;
            end

            for (k = 0; k < N; k = k + 1) begin      // tap it
                tap = pattern[k];
                ticks(step);
            end
            ticks(10);                               // let go only after the recording
            tap = 0;
            ticks(100);
            if (recording) wrong = wrong + 1;

            play = 1; ticks(50); play = 0;           // BTN1
            // It is playing since a few ticks. Go to the middle of sample 1
            wait (my_circuit.place == 1);
            ticks(MS / 2);
            for (k = 1; k < N; k = k + 1) begin
                if (!playing || light !== pattern[k]) wrong = wrong + 1;
                ticks(MS);
            end
            if (playing) wrong = wrong + 1;
            if (10 * my_circuit.extra_digits[7:4] + my_circuit.extra_digits[3:0] != changes % 100) wrong = wrong + 1;
            ticks(100);
        end
        $display("10 recordings played back, %0d wrong", wrong);
        $finish;
    end
endmodule

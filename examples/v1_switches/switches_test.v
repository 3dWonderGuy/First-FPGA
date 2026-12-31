// Plays the part of the fingers: it moves the switches and checks the lights.
// This file is only for the simulation. It never goes on the board.
`timescale 1ns / 1ps
module switches_test;
    reg  [9:0] sw = 0;
    wire [9:0] led;
    integer i, wrong = 0;

    switches my_circuit (.sw(sw), .led(led));     // the circuit we test

    initial begin
        for (i = 0; i < 1024; i = i + 1) begin    // ten switches: 1024 combinations
            sw = i;
            #10;                                  // wait 10 nanoseconds
            if (led !== sw) wrong = wrong + 1;
        end
        $display("Tried 1024 combinations, %0d wrong", wrong);
        $finish;
    end
endmodule

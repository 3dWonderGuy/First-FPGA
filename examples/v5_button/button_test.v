// Plays a button that bounces, and checks that each press counts once.
`timescale 1ns / 1ps
module button_test;
    reg clk = 0, btn = 0, clr = 0;
    wire [4:0] quick, clean;
    integer press, wrong = 0;

    button_counter #(.STEADY(20)) my_circuit
        (.clk(clk), .btn_count(btn), .btn_clear(clr), .quick(quick), .clean(clean));

    always #5 clk = ~clk;

    // Goes to the new value, but jumps back and forth a few times first
    task move_to(input value, input integer bounces);
        integer k;
        begin
            for (k = 0; k < bounces; k = k + 1) begin
                btn = value;  #(20 + $urandom % 100);
                btn = ~value; #(20 + $urandom % 100);
            end
            btn = value;
            #500;                    // now steady for 50 ticks
        end
    endtask

    initial begin
        #103;
        for (press = 1; press <= 10; press = press + 1) begin
            move_to(1, press % 3);
            move_to(0, press % 2);
            if (clean !== press) wrong = wrong + 1;
        end
        $display("10 presses: clean counted %0d, quick counted %0d", clean, quick);

        btn = 1; #100; btn = 0; #500;       // a spike of only 10 ticks
        if (clean !== 10) wrong = wrong + 1;

        clr = 1; #500; clr = 0; #500;       // the clear button
        if (clean !== 0 || quick !== 0) wrong = wrong + 1;

        $display("%0d wrong", wrong);
        $finish;
    end
endmodule

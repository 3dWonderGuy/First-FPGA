// Measures how long the light is on, for all 256 levels, and follows the colours.
`timescale 1ns / 1ps
module fade_test;
    reg clk = 0;
    reg [7:0] sw = 0;
    wire by_hand, full, plain, smooth, red, green, blue;
    integer i, k, on, wrong = 0, steps = 0, pure = 0;
    integer r, g, b, old_r, old_g, old_b, l, old_l, top = 0, bottom = 999;

    fade_top #(.STEP(2), .SLOW(10), .SPEED(10)) my_circuit
        (.clk(clk), .sw(sw), .by_hand(by_hand), .full(full), .plain(plain), .smooth(smooth),
         .red(red), .green(green), .blue(blue));

    always #5 clk = ~clk;

    function integer jump(input integer x, input integer y);
        jump = (x > y) ? x - y : y - x;
    endfunction

    initial begin
        // One round is 255 steps of 2 ticks
        for (i = 0; i < 256; i = i + 1) begin
            sw = i;
            repeat (3) @(negedge clk);
            on = 0;
            for (k = 0; k < 510; k = k + 1) begin
                @(negedge clk);
                on = on + by_hand;
            end
            if (on != 2 * i) wrong = wrong + 1;
        end
        $display("Measured 256 levels, %0d wrong", wrong);

        // Colours: one full, one off, and never a jump
        old_r = my_circuit.r; old_g = my_circuit.g; old_b = my_circuit.b; old_l = my_circuit.level;
        for (i = 0; i < 1600; i = i + 1) begin
            repeat (10) @(negedge clk);
            r = my_circuit.r; g = my_circuit.g; b = my_circuit.b; l = my_circuit.level;
            if (r != 255 && g != 255 && b != 255) wrong = wrong + 1;
            if (r != 0 && g != 0 && b != 0)       wrong = wrong + 1;
            if (jump(r, old_r) + jump(g, old_g) + jump(b, old_b) > 1) wrong = wrong + 1;
            if (jump(l, old_l) != 1)              wrong = wrong + 1;
            if (r + g + b == 255 && (r == 255 || g == 255 || b == 255)) pure = pure + 1;
            if (l > top) top = l;
            if (l < bottom) bottom = l;
            old_r = r; old_g = g; old_b = b; old_l = l;
        end
        $display("Followed 1600 steps: breathing from %0d to %0d, %0d wrong", bottom, top, wrong);
        $finish;
    end
endmodule

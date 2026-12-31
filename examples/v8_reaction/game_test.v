// A player whose reaction time we know exactly.
`timescale 1ns / 1ps
module game_test;
    localparam MS = 20;                  // one "millisecond" is only 20 ticks here
    reg clk = 0, btn = 0;
    wire [9:0] led;
    wire red, green, blue, dp;
    wire [3:0] an;
    wire [6:0] seg;
    integer i, k, want, got, waited, best = 9999, shortest = 99999, longest = 0, wrong = 0;

    game_top #(.MS(MS), .STEADY(60), .TURN(10)) my_circuit
        (.clk(clk), .btn(btn), .show_best(1'b0), .led(led), .red(red), .green(green), .blue(blue),
         .an(an), .seg(seg), .dp(dp));

    always #5 clk = ~clk;

    task ms(input integer n); repeat (n * MS) @(negedge clk); endtask

    task press;                          // a press that bounces, also when you let go
        begin
            for (k = 0; k < 3; k = k + 1) begin
                btn = 1; repeat (5) @(negedge clk);
                btn = 0; repeat (4) @(negedge clk);
            end
            btn = 1; ms(50);
            for (k = 0; k < 3; k = k + 1) begin
                btn = 0; repeat (4) @(negedge clk);
                btn = 1; repeat (5) @(negedge clk);
            end
            btn = 0;
        end
    endtask

    task check(input ok, input integer number);
        if (!ok) begin
            wrong = wrong + 1;
            $display("Check %0d failed at %0t", number, $time);
        end
    endtask

    function integer decimal(input [15:0] d);
        decimal = 1000 * d[15:12] + 100 * d[11:8] + 10 * d[7:4] + d[3:0];
    endfunction

    initial begin
        ms(3);
        for (i = 0; i < 30; i = i + 1) begin
            press;
            ms($urandom % 7);
            waited = 0;
            while (led == 0 && waited < 6000) begin ms(1); waited = waited + 1; end
            if (waited < shortest) shortest = waited;
            if (waited > longest)  longest  = waited;
            check(led === 10'h3FF, 1);
            // The light has been on for less than 1 ms. Start again at an exact moment
            want = 1 + $urandom % 1500;
            while (decimal(my_circuit.result) < want) @(negedge clk);   // the light is on for 'want' ms
            repeat (6) @(negedge clk);
            press;
            got = decimal(my_circuit.result);
            check(got == want, 2);
            check(green === 0 || want <= best, 3);
            if (want < best) best = want;
            check(decimal(my_circuit.best) == best, 4);
            check(led === 0, 5);
            ms(600);
        end
        $display("30 games. The wait was between %0d and %0d ms", shortest, longest);

        press; ms(300); press;                       // too early
        check(my_circuit.early, 6);
        ms(6000);
        check(my_circuit.early && led === 0, 7);

        press; ms(100); btn = 1; ms(6000);           // pressed early and held
        check(my_circuit.early, 8);
        btn = 0; ms(600);

        press;                                       // asleep: it stops at 9999
        ms(17000);
        check(decimal(my_circuit.result) == 9999 && led === 0, 9);
        check(decimal(my_circuit.best) == best, 10);
        $display("%0d wrong", wrong);
        $finish;
    end
endmodule

// A thief who tries all 256 codes.
`timescale 1ns / 1ps
module lock_test;
    reg clk = 0;
    reg [3:0] btn = 0;
    wire [3:0] led, an;
    wire [6:0] seg;
    wire red, green, blue, dp;
    integer code, opened = 0, wrong = 0;

    lock_top #(.STEADY(4), .PAUSE(200), .TURN(10)) my_circuit
        (.clk(clk), .btn(btn), .led(led), .red(red), .green(green), .blue(blue), .an(an), .seg(seg), .dp(dp));

    always #5 clk = ~clk;

    task press(input [1:0] number);
        begin
            btn[number] = 1; #120;
            btn = 0;         #120;
        end
    endtask

    task check(input ok);
        if (!ok) wrong = wrong + 1;
    endtask

    initial begin
        #203;
        for (code = 0; code < 256; code = code + 1) begin
            press(code[7:6]);
            press(code[5:4]);
            press(code[3:2]);
            press(code[1:0]);
            if (my_circuit.open) begin
                opened = opened + 1;
                $display("It opened with BTN%0d BTN%0d BTN%0d BTN%0d", code[7:6], code[5:4], code[3:2], code[1:0]);
                press(0);                       // close it again
            end
            #2500;                              // wait until it is not red any more
            check(led === 4'b0000 && !my_circuit.wrong);
        end
        $display("Tried 256 codes, %0d opened it", opened);
        check(opened == 1);

        press(1); check(led === 4'b0001);       // the lights follow
        press(3); check(led === 4'b0011);
        press(0); check(led === 4'b0111);
        press(2); check(led === 4'b1111);
        press(3); check(led === 4'b0000);       // closed

        btn = 4'b1010; #120; btn = 0; #120;     // two buttons together are wrong
        check(my_circuit.wrong && my_circuit.tries == 1);
        press(1); check(led === 4'b0000);       // no second chance while it is red
        $display("%0d wrong", wrong);
        $finish;
    end
endmodule

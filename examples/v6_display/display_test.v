// Reads the display like an eye, and checks every number from 0 to 9999.
`timescale 1ns / 1ps
module display_test;
    reg clk = 0, btn = 0, clr = 0, sw = 0;
    wire [3:0] an;
    wire [6:0] seg;
    wire dp;
    integer n, i, seen, wrong = 0;

    number_counter #(.STEADY(5), .TURN(10), .STEP(60)) my_circuit
        (.clk(clk), .btn_count(btn), .btn_clear(clr), .sw_auto(sw), .an(an), .seg(seg), .dp(dp));

    always #5 clk = ~clk;

    // The eye: remembers which bars were on at each digit
    reg [6:0] eye [0:3];
    always @(negedge clk)
        case (an)
            4'b1110: eye[0] = ~seg;
            4'b1101: eye[1] = ~seg;
            4'b1011: eye[2] = ~seg;
            4'b0111: eye[3] = ~seg;
            4'b1111: ;                              // all dark
            default: wrong = wrong + 1;             // two at once
        endcase

    // From bars back to a number. Bars are named A (top), then round to F, G in the middle
    function integer read(input [6:0] gfedcba);
        case (gfedcba)
            7'b0111111: read = 0;
            7'b0000110: read = 1;
            7'b1011011: read = 2;
            7'b1001111: read = 3;
            7'b1100110: read = 4;
            7'b1101101: read = 5;
            7'b1111101: read = 6;
            7'b0000111: read = 7;
            7'b1111111: read = 8;
            7'b1101111: read = 9;
            default:    read = -100000;
        endcase
    endfunction

    task look(input integer want);
        begin
            seen = 1000 * read(eye[3]) + 100 * read(eye[2]) + 10 * read(eye[1]) + read(eye[0]);
            if (seen !== want) begin
                wrong = wrong + 1;
                if (wrong < 5) $display("It shows %0d, but it should be %0d", seen, want);
            end
        end
    endtask

    initial begin
        #1000 look(0);
        for (i = 1; i <= 12; i = i + 1) begin       // twelve presses of BTN0
            btn = 1; #500 btn = 0; #500 look(i);
        end
        clr = 1; #500 clr = 0; #500 look(0);        // BTN1

        @(posedge my_circuit.step) #100 sw = 1;     // SW0: count by itself
        for (n = 1; n <= 10003; n = n + 1) begin
            @(posedge my_circuit.step);             // the next step: still the old number
            look(n - 1 > 9999 ? n - 10001 : n - 1);
        end
        $display("Read more than 10000 numbers, %0d wrong", wrong);
        $finish;
    end
endmodule

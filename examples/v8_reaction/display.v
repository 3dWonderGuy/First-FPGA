// Shows four digits. They share their wires, so they take turns.
module display #(
    parameter TURN = 100_000         // how long each digit is on: 1 ms at 100 MHz
)(
    input  wire        clk,
    input  wire [15:0] digits,       // four digits of 4 bits, the right one is [3:0]
    output reg  [3:0]  an = 4'b1111, // which digit is on (0 = on)
    output reg  [6:0]  seg = 7'b1111111
);
    reg [16:0] count = 0;
    reg [1:0]  turn  = 0;            // whose turn it is: 0, 1, 2, 3, 0, 1 ...

    always @(posedge clk)
        if (count == TURN - 1) begin
            count <= 0;
            turn  <= turn + 1;
        end else
            count <= count + 1;

    // Pick the four bits of the digit whose turn it is
    reg [3:0] now;
    always @(*)
        case (turn)
            2'd0: now = digits[3:0];
            2'd1: now = digits[7:4];
            2'd2: now = digits[11:8];
            2'd3: now = digits[15:12];
        endcase

    wire [6:0] bars;
    digit_to_segments table1 (.digit(now), .seg(bars));

    always @(posedge clk) begin
        seg <= bars;
        an  <= 4'b1111;              // all off ...
        if (count >= TURN / 100)     // ... also for a moment at the start of each turn
            an[turn] <= 0;           // ... and then only this one on
    end
endmodule

// A number that goes slowly from 0 to 255 and back.
module breathe #(
    parameter SPEED = 1_000_000          // ticks for each step: 10 ms
)(
    input  wire       clk,
    output reg  [7:0] level = 0
);
    reg [19:0] count = 0;
    reg        up = 1;

    always @(posedge clk)
        if (count == SPEED - 1) begin
            count <= 0;
            if (up) level <= level + 1;
            else    level <= level - 1;
            if (level == 254 && up) up <= 0;     // 255 is next: turn round there
            if (level == 1 && !up)  up <= 1;     // 0 is next
        end else
            count <= count + 1;
endmodule

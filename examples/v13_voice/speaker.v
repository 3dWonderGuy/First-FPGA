// Plays numbers on a pin that knows only 0 and 1. clk is 25 MHz.
module speaker (
    input  wire               clk,
    input  wire signed [15:0] level,     // 0 is silence
    output reg                audio = 0
);
    // Keep adding. Each time the sum runs over, send a 1. A high level runs over more often
    reg [1:0]  div = 0;
    reg [15:0] sum = 0;
    wire [15:0] positive = level + 16'h8000;     // 0 to 65535, silence in the middle
    always @(posedge clk) begin
        div <= div + 1;
        if (div == 0) {audio, sum} <= sum + positive;
    end
endmodule

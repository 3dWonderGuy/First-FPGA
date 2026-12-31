// Goes round the colour circle: red, yellow, green, cyan, blue, magenta, red.
module rainbow #(
    parameter SPEED = 500_000            // ticks for each step: 5 ms
)(
    input  wire       clk,
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue
);
    reg [18:0] count = 0;
    reg [7:0]  rise  = 0;                // goes from 0 to 255 in each part
    reg [2:0]  part  = 0;                // the circle has six parts

    always @(posedge clk)
        if (count == SPEED - 1) begin
            count <= 0;
            rise  <= rise + 1;           // after 255 comes 0 ...
            if (rise == 255)             // ... and the next part begins
                part <= (part == 5) ? 0 : part + 1;
        end else
            count <= count + 1;

    wire [7:0] fall = 255 - rise;

    always @(*)
        case (part)                      // one is full, one is off, one moves
            0:       {red, green, blue} = {8'd255, rise,   8'd0};     // red to yellow
            1:       {red, green, blue} = {fall,   8'd255, 8'd0};     // yellow to green
            2:       {red, green, blue} = {8'd0,   8'd255, rise};     // green to cyan
            3:       {red, green, blue} = {8'd0,   fall,   8'd255};   // cyan to blue
            4:       {red, green, blue} = {rise,   8'd0,   8'd255};   // blue to magenta
            default: {red, green, blue} = {8'd255, 8'd0,   fall};     // magenta to red
        endcase
endmodule

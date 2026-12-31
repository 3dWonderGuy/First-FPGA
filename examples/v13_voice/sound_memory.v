// Remembers 2^BITS samples. The even ones are in one memory, the odd ones in another,
// so that neither gets longer than 32,768 places (see V12).
module sound_memory #(
    parameter BITS = 16
)(
    input  wire                   clk,
    input  wire                   write,
    input  wire        [BITS-1:0] address,
    input  wire signed [15:0]     in,
    output wire signed [15:0]     out        // one tick later
);
    reg [15:0] even [0:2**(BITS-1)-1];
    reg [15:0] odd  [0:2**(BITS-1)-1];
    wire [BITS-2:0] place = address[BITS-1:1];

    reg [15:0] out_even = 0, out_odd = 0;
    reg        is_odd = 0;
    always @(posedge clk) begin
        if (write & ~address[0]) even[place] <= in;
        out_even <= even[place];
    end
    always @(posedge clk) begin
        if (write & address[0]) odd[place] <= in;
        out_odd <= odd[place];
    end
    always @(posedge clk) is_odd <= address[0];
    assign out = is_odd ? out_odd : out_even;
endmodule

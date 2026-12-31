// A memory with 2^BITS places. Each place holds one bit here.
module memory #(
    parameter BITS = 13                  // 13 address bits: 8192 places
)(
    input  wire            clk,
    input  wire            write,        // 1 = store 'in' at this tick
    input  wire [BITS-1:0] address,      // which place
    input  wire            in,
    output reg             out           // what is there, one tick later
);
    reg data [0:2**BITS-1];              // the memory itself

    always @(posedge clk) begin
        if (write) data[address] <= in;
        out <= data[address];
    end
endmodule

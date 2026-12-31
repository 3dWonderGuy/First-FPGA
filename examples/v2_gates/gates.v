// Two switches go into seven gates. Each gate has its own light.
module gates (
    input  wire       a,      // SW0
    input  wire       b,      // SW1
    output wire [6:0] led
);
    assign led[0] = a & b;       // AND:  both
    assign led[1] = a | b;       // OR:   at least one
    assign led[2] = a ^ b;       // XOR:  exactly one
    assign led[3] = ~a;          // NOT:  the opposite of a
    assign led[4] = ~(a & b);    // NAND: not both
    assign led[5] = ~(a | b);    // NOR:  none
    assign led[6] = ~(a ^ b);    // XNOR: both the same
endmodule

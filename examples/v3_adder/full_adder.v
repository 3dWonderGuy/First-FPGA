// Adds three single bits: a, b and the carry from the column before.
module full_adder (
    input  wire a,
    input  wire b,
    input  wire carry_in,
    output wire sum,
    output wire carry_out
);
    assign sum       = a ^ b ^ carry_in;                    // 1 if an odd number of inputs is 1
    assign carry_out = (a & b) | (carry_in & (a ^ b));      // 1 if at least two inputs are 1
endmodule

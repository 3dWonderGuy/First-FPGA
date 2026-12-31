// Adds two numbers from 0 to 15. Four full adders in a row.
module adder4 (
    input  wire [3:0] a,       // SW3 to SW0
    input  wire [3:0] b,       // SW7 to SW4
    output wire [4:0] sum      // LD4 to LD0
);
    wire c1, c2, c3;           // the carries that go from one column to the next

    full_adder column0 (.a(a[0]), .b(b[0]), .carry_in(1'b0), .sum(sum[0]), .carry_out(c1));
    full_adder column1 (.a(a[1]), .b(b[1]), .carry_in(c1),   .sum(sum[1]), .carry_out(c2));
    full_adder column2 (.a(a[2]), .b(b[2]), .carry_in(c2),   .sum(sum[2]), .carry_out(c3));
    full_adder column3 (.a(a[3]), .b(b[3]), .carry_in(c3),   .sum(sum[3]), .carry_out(sum[4]));
endmodule

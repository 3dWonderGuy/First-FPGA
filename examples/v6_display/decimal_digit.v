// Counts from 0 to 9, then starts again and tells the next digit.
module decimal_digit (
    input  wire       clk,
    input  wire       clear,
    input  wire       add,           // 1 for one tick: count one more
    output reg  [3:0] value = 0,
    output wire       carry          // 1 when this digit goes from 9 to 0
);
    assign carry = add & (value == 9);

    always @(posedge clk)
        if (clear || carry)
            value <= 0;
        else if (add)
            value <= value + 1;
endmodule

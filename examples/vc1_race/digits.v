// Turns a number into decimal digits, all at once and without a clock.
// 1234 becomes 0x01234: four bits for each digit.
module digits (
    input  wire [15:0] number,           // 0 to 65535
    output reg  [19:0] out               // five digits
);
    // Move the number in from the right, bit by bit. Each move doubles the digits.
    // 5 + 5 is 10, so a digit of 5 or more needs a carry: add 3 before it is doubled
    integer i, d;
    always @(*) begin
        out = 0;
        for (i = 15; i >= 0; i = i - 1) begin
            for (d = 0; d < 5; d = d + 1)
                if (out[4*d +: 4] >= 5) out[4*d +: 4] = out[4*d +: 4] + 3;
            out = {out[18:0], number[i]};
        end
    end
endmodule

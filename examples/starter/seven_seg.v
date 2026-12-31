// Shows a 16-bit number as four hex digits.
// Only one digit is lit at a time. Each gets 1 ms, so your eye sees all four.
module seven_seg (
    input  wire        clk,      // 100 MHz
    input  wire [31:0] value,    // [15:0] number, [19:16] points, [23:20] digits to switch off
    output reg  [3:0]  seg_an,   // 0 = this digit is on
    output reg  [6:0]  seg,      // A..G, 0 = this segment is on
    output reg         seg_dp    // 0 = point is on
);
    reg [16:0] tick  = 0;
    reg [1:0]  digit = 0;

    always @(posedge clk)
        if (tick == 99_999) begin
            tick  <= 0;
            digit <= digit + 1;
        end else
            tick <= tick + 1;

    wire [3:0] nibble = value[digit*4 +: 4];
    wire       off    = value[20 + digit];
    // Dark for the first 10 us of each turn, so digits do not smear together
    wire       gap    = (tick < 1000);

    always @(posedge clk) begin
        seg_an        <= 4'b1111;
        seg_an[digit] <= off | gap;
        seg_dp        <= ~value[16 + digit];
        case (nibble)               //  GFEDCBA
            4'h0: seg <= 7'b1000000;
            4'h1: seg <= 7'b1111001;
            4'h2: seg <= 7'b0100100;
            4'h3: seg <= 7'b0110000;
            4'h4: seg <= 7'b0011001;
            4'h5: seg <= 7'b0010010;
            4'h6: seg <= 7'b0000010;
            4'h7: seg <= 7'b1111000;
            4'h8: seg <= 7'b0000000;
            4'h9: seg <= 7'b0010000;
            4'hA: seg <= 7'b0001000;
            4'hB: seg <= 7'b0000011;
            4'hC: seg <= 7'b1000110;
            4'hD: seg <= 7'b0100001;
            4'hE: seg <= 7'b0000110;
            4'hF: seg <= 7'b0001110;
        endcase
    end
endmodule

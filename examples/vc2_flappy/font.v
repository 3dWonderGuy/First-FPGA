// The letters: 8 x 8 dots for each sign, with the usual numbers (ASCII) from 32 to 95.
module font (
    input  wire [5:0] sign,              // ASCII number minus 32
    input  wire [2:0] row,
    input  wire [2:0] column,            // 0 is on the left
    output wire       on
);
    reg [63:0] picture;                  // two hex digits for each row
    always @(*)
        case (sign)
            6'd1: picture = 64'h1010_1010_1000_1000;    // !
            6'd13: picture = 64'h0000_007C_0000_0000;    // -
            6'd14: picture = 64'h0000_0000_0030_3000;    // .
            6'd16: picture = 64'h3844_4C54_6444_3800;    // 0
            6'd17: picture = 64'h1030_1010_1010_3800;    // 1
            6'd18: picture = 64'h3844_0408_1020_7C00;    // 2
            6'd19: picture = 64'h7C08_1008_0444_3800;    // 3
            6'd20: picture = 64'h0818_2848_7C08_0800;    // 4
            6'd21: picture = 64'h7C40_7804_0444_3800;    // 5
            6'd22: picture = 64'h1820_4078_4444_3800;    // 6
            6'd23: picture = 64'h7C04_0810_2020_2000;    // 7
            6'd24: picture = 64'h3844_4438_4444_3800;    // 8
            6'd25: picture = 64'h3844_443C_0408_3000;    // 9
            6'd26: picture = 64'h0030_3000_3030_0000;    // :
            6'd31: picture = 64'h3844_0408_1000_1000;    // ?
            6'd33: picture = 64'h3844_447C_4444_4400;    // A
            6'd34: picture = 64'h7844_4478_4444_7800;    // B
            6'd35: picture = 64'h3844_4040_4044_3800;    // C
            6'd36: picture = 64'h7844_4444_4444_7800;    // D
            6'd37: picture = 64'h7C40_4078_4040_7C00;    // E
            6'd38: picture = 64'h7C40_4078_4040_4000;    // F
            6'd39: picture = 64'h3844_405C_4444_3C00;    // G
            6'd40: picture = 64'h4444_447C_4444_4400;    // H
            6'd41: picture = 64'h3810_1010_1010_3800;    // I
            6'd42: picture = 64'h1C08_0808_0848_3000;    // J
            6'd43: picture = 64'h4448_5060_5048_4400;    // K
            6'd44: picture = 64'h4040_4040_4040_7C00;    // L
            6'd45: picture = 64'h446C_5454_4444_4400;    // M
            6'd46: picture = 64'h4464_544C_4444_4400;    // N
            6'd47: picture = 64'h3844_4444_4444_3800;    // O
            6'd48: picture = 64'h7844_4478_4040_4000;    // P
            6'd49: picture = 64'h3844_4444_5448_3400;    // Q
            6'd50: picture = 64'h7844_4478_5048_4400;    // R
            6'd51: picture = 64'h3C40_4038_0404_7800;    // S
            6'd52: picture = 64'h7C10_1010_1010_1000;    // T
            6'd53: picture = 64'h4444_4444_4444_3800;    // U
            6'd54: picture = 64'h4444_4444_4428_1000;    // V
            6'd55: picture = 64'h4444_4454_546C_4400;    // W
            6'd56: picture = 64'h4444_2810_2844_4400;    // X
            6'd57: picture = 64'h4444_2810_1010_1000;    // Y
            6'd58: picture = 64'h7C04_0810_2040_7C00;    // Z
            default: picture = 0;
        endcase
    assign on = picture[63 - {row, column}];
endmodule

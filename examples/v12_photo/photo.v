// Finds the right dot of the photo and changes it, as the switches say.
module photo (
    input  wire       clk,
    input  wire [9:0] x,                 // the dot that is being sent now
    input  wire [9:0] y,
    input  wire [4:0] sw,
    output wire [7:0] red,
    output wire [7:0] green,
    output wire [7:0] blue
);
    // The memory answers one tick later. So ask now for the dot that comes next
    wire       line_end = (x == 799);
    wire [9:0] next_x = line_end ? 0 : x + 1;
    wire [9:0] next_y = !line_end ? y : (y == 524) ? 0 : y + 1;

    // Each dot of the photo is 2 x 2 dots on the screen: leave out the lowest bit
    wire [8:0] column0 = next_x[9:1];
    wire [8:0] row0    = next_y[9:1];

    // Filters that change WHERE we look
    wire [8:0] column1 = sw[2] ? 319 - column0 : column0;                  // mirror
    wire [8:0] row1    = sw[3] ? 239 - row0    : row0;                     // upside down
    wire [8:0] column  = sw[4] ? {column1[8:3], 3'b000} : column1;         // big squares
    wire [8:0] row     = sw[4] ? {row1[8:3],    3'b000} : row1;

    wire inside = (next_x < 640) && (next_y < 480);
    wire [16:0] address = inside ? row * 320 + column : 0;

    wire [11:0] c;
    photo_memory my_memory (.clk(clk), .address(address), .colour(c));

    // Filters that change WHAT we see
    wire [5:0]  sum  = c[11:8] + 2 * c[7:4] + c[3:0];                      // green counts twice
    wire [3:0]  grey = sum[5:2];                                           // divided by 4
    wire [11:0] c1   = sw[1] ? {3{grey}} : c;                              // black and white
    wire [11:0] c2   = sw[0] ? ~c1 : c1;                                   // negative

    // 4 bits to 8 bits: write them twice, so 0 stays 0 and 15 becomes 255
    assign red   = {2{c2[11:8]}};
    assign green = {2{c2[7:4]}};
    assign blue  = {2{c2[3:0]}};
endmodule

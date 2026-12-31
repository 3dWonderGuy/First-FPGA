// Draws Flappy Bird on an HDMI screen. A program tells it where everything is.
//
// One order has 32 bits: [31:28] says what it is about, the rest is the value.
//   0: bird      [8:0] top, [10:9] wing 0 to 2
//   1, 2, 3: pipes   [9:0] left side + 72, [18:10] top of the gap, [26:19] height of the gap
//   4: ground    [4:0] how far it has moved, [8] night
//   5: text      [8:0] place (20 in a row, 15 rows), [21:16] sign, ASCII minus 32
module flappy_picture (
    input  wire        clk,              // 100 MHz
    input  wire [31:0] order,
    output reg  [31:0] answer = 0,       // [15:0] counts the pictures, [31:16] always F1AB
    output wire        hdmi_clk_p,
    output wire        hdmi_clk_n,
    output wire [2:0]  hdmi_d_p,
    output wire [2:0]  hdmi_d_n
);
    // The mailbox: put each order into its own box
    reg [26:0] box [0:4];
    reg [5:0]  text [0:511];
    integer i;
    initial begin
        for (i = 0; i < 5; i = i + 1)   box[i] = 27'd1023;    // pipes far outside
        for (i = 0; i < 512; i = i + 1) text[i] = 0;
    end
    reg [31:0] o = 0;
    always @(posedge clk) begin
        o <= order;
        if (o[31:28] < 5)  box[o[30:28]] <= o[26:0];
        if (o[31:28] == 5) text[o[8:0]] <= o[21:16];
    end

    wire dot, new_picture;
    wire [9:0] x, y;
    wire [7:0] red, green, blue;
    screen my_screen
        (.clk(clk), .dot(dot), .x(x), .y(y), .new_picture(new_picture),
         .red(red), .green(green), .blue(blue),
         .hdmi_clk_p(hdmi_clk_p), .hdmi_clk_n(hdmi_clk_n), .hdmi_d_p(hdmi_d_p), .hdmi_d_n(hdmi_d_n));

    // Take over all boxes at once, between two pictures. Otherwise a pipe could
    // move while it is being drawn, and break in the middle
    reg [26:0] now [0:4];
    reg [15:0] pictures = 0;
    integer k;
    initial for (k = 0; k < 5; k = k + 1) now[k] = 27'd1023;
    always @(posedge dot)
        if (y == 524 && x == 0) for (k = 0; k < 5; k = k + 1) now[k] <= box[k];
    always @(posedge dot) if (new_picture) pictures <= pictures + 1;
    always @(posedge clk) answer <= {16'hF1AB, pictures};

    // Text: each sign is 32 x 32 dots. The shadow is the same text, 4 dots further
    wire [9:0] sx = x - 4, sy = y - 4;
    wire letter_on, shadow_on;
    wire [5:0] sign_l = text[y[8:5] * 20 + x[9:5]];
    wire [5:0] sign_s = text[sy[8:5] * 20 + sx[9:5]];
    font f1 (.sign(sign_l), .row(y[4:2]),  .column(x[4:2]),  .on(letter_on));
    font f2 (.sign(sign_s), .row(sy[4:2]), .column(sx[4:2]), .on(shadow_on));

    flappy_paint my_paint
        (.x(x), .y(y), .bird_y(now[0][8:0]), .wing(now[0][10:9]),
         .pipe0(now[1]), .pipe1(now[2]), .pipe2(now[3]),
         .scroll(now[4][4:0]), .night(now[4][8]),
         .letter(letter_on), .shadow(shadow_on && x >= 4 && y >= 4),
         .red(red), .green(green), .blue(blue));
endmodule

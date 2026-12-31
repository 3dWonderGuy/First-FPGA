// Pong: the screen, the rules, the painter, two buttons and the score.
module pong (
    input  wire       clk,
    input  wire       btn_right,         // BTN0
    input  wire       btn_left,          // BTN1
    output wire       hdmi_clk_p,
    output wire       hdmi_clk_n,
    output wire [2:0] hdmi_d_p,
    output wire [2:0] hdmi_d_n,
    output wire [3:0] an,
    output wire [6:0] seg,
    output wire       dp
);
    wire dot, new_picture;
    wire [9:0] x, y;
    wire [7:0] red, green, blue;
    screen my_screen
        (.clk(clk), .dot(dot), .x(x), .y(y), .new_picture(new_picture),
         .red(red), .green(green), .blue(blue),
         .hdmi_clk_p(hdmi_clk_p), .hdmi_clk_n(hdmi_clk_n), .hdmi_d_p(hdmi_d_p), .hdmi_d_n(hdmi_d_n));

    // From here on, everything uses the clock 'dot'. It is four times slower than clk,
    // so 10 ms are only 250,000 ticks
    wire left, right;
    button #(.STEADY(250_000)) b0 (.clk(dot), .pin(btn_right), .level(right), .pressed());
    button #(.STEADY(250_000)) b1 (.clk(dot), .pin(btn_left),  .level(left),  .pressed());

    wire [9:0] ball_x, ball_y, paddle;
    wire missed, point, restart;
    rules my_rules
        (.clk(dot), .move(new_picture), .left(left), .right(right),
         .ball_x(ball_x), .ball_y(ball_y), .paddle(paddle),
         .missed(missed), .point(point), .restart(restart));

    paint my_paint
        (.x(x), .y(y), .ball_x(ball_x), .ball_y(ball_y), .paddle(paddle), .missed(missed),
         .red(red), .green(green), .blue(blue));

    wire [15:0] score;
    wire c0, c1, c2;
    decimal_digit d0 (.clk(dot), .clear(restart), .add(point), .value(score[3:0]),   .carry(c0));
    decimal_digit d1 (.clk(dot), .clear(restart), .add(c0),    .value(score[7:4]),   .carry(c1));
    decimal_digit d2 (.clk(dot), .clear(restart), .add(c1),    .value(score[11:8]),  .carry(c2));
    decimal_digit d3 (.clk(dot), .clear(restart), .add(c2),    .value(score[15:12]), .carry());
    assign dp = 1;
    display #(.TURN(25_000)) my_display (.clk(dot), .digits(score), .an(an), .seg(seg));
endmodule

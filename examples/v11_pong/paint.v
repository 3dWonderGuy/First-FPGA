// Which colour has the dot at x, y? There is no memory: every dot is worked out just in time.
module paint (
    input  wire [9:0] x,
    input  wire [9:0] y,
    input  wire [9:0] ball_x,
    input  wire [9:0] ball_y,
    input  wire [9:0] paddle,
    input  wire       missed,
    output reg  [7:0] red,
    output reg  [7:0] green,
    output reg  [7:0] blue
);
    // Shapes are questions: is this dot inside?
    wire wall       = (x < 10) || (x >= 630) || (y < 10);
    wire in_paddle  = (x >= paddle) && (x < paddle + 100) && (y >= 440) && (y < 450);

    // A circle: is the distance to the middle at most 10?  a*a + b*b <= 10*10
    wire signed [10:0] a = $signed({1'b0, x}) - $signed({1'b0, ball_x});
    wire signed [10:0] b = $signed({1'b0, y}) - $signed({1'b0, ball_y});
    wire signed [21:0] distance2 = a * a + b * b;
    wire in_ball    = (distance2 <= 100);

    wire dark_field = x[5] ^ y[5];       // squares of 32 dots, like a chess board

    always @(*)
        if      (wall)       {red, green, blue} = 24'h808080;    // the first true line wins,
        else if (in_ball)    {red, green, blue} = 24'hFFD000;    // so the ball is in front
        else if (in_paddle)  {red, green, blue} = 24'h40FF40;
        else if (missed)     {red, green, blue} = 24'h600000;
        else if (dark_field) {red, green, blue} = 24'h000030;
        else                 {red, green, blue} = 24'h000048;
endmodule

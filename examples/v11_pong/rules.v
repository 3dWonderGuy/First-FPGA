// The rules of the game. Everything moves once per picture.
module rules (
    input  wire       clk,
    input  wire       move,              // 1 for one tick per picture
    input  wire       left,              // the buttons
    input  wire       right,
    output reg  [9:0] ball_x = 320,      // the middle of the ball
    output reg  [9:0] ball_y = 100,
    output reg  [9:0] paddle = 270,      // the left end of the paddle, it is 100 wide
    output wire       missed,
    output wire       point,             // 1 for one tick when the paddle hits the ball
    output wire       restart            // 1 for one tick when a new game begins
);
    reg       go_right = 1, go_down = 1;
    reg [5:0] rest = 0;                  // pictures to wait after a miss
    assign missed = (rest != 0);

    reg [7:0] chance = 0;                // never stops, as in V8
    always @(posedge clk) chance <= chance + 1;

    // Does the paddle hit the ball now?
    wire at_paddle = (ball_y >= 426) && (ball_y <= 438);
    wire above     = (ball_x + 8 >= paddle) && (ball_x <= paddle + 108);
    wire hit       = go_down && at_paddle && above;
    assign point   = move && !missed && hit;
    assign restart = move && (rest == 1);

    always @(posedge clk)
        if (move) begin
            // The paddle, 6 dots per picture, but not into the walls
            if (left  && !right && paddle >= 16)  paddle <= paddle - 6;
            if (right && !left  && paddle <= 524) paddle <= paddle + 6;

            if (missed) begin
                rest <= rest - 1;
                if (rest == 1) begin                 // a new ball
                    ball_x   <= 200 + chance;
                    ball_y   <= 60;
                    go_right <= chance[0];
                    go_down  <= 1;
                end
            end else begin
                // The ball: 3 dots to the side and 4 up or down
                ball_x <= go_right ? ball_x + 3 : ball_x - 3;
                ball_y <= go_down  ? ball_y + 4 : ball_y - 4;
                // Turn round at the walls and at the paddle
                if (ball_x >= 614) go_right <= 0;
                if (ball_x <= 25)  go_right <= 1;
                if (ball_y <= 24)  go_down  <= 1;
                if (hit)           go_down  <= 0;
                if (ball_y >= 472) rest <= 60;       // too low: missed, wait one second
            end
        end
endmodule

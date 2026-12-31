// The game with its button, lights and display.
module game_top #(
    parameter MS     = 100_000,
    parameter STEADY = 1_000_000,
    parameter TURN   = 100_000
)(
    input  wire       clk,
    input  wire       btn,               // BTN0
    input  wire       show_best,         // SW0
    output wire [9:0] led,
    output wire       red,
    output wire       green,
    output wire       blue,
    output wire [3:0] an,
    output wire [6:0] seg,
    output wire       dp
);
    // The same button twice: once careful, once fast
    wire start, hit, down;
    button #(.STEADY(STEADY)) careful (.clk(clk), .pin(btn), .level(),     .pressed(start));
    button #(.STEADY(1))      fast    (.clk(clk), .pin(btn), .level(down), .pressed(hit));

    wire go, early, waiting, record;
    wire [15:0] result, best;
    game #(.MS(MS)) my_game
        (.clk(clk), .start(start), .hit(hit), .down(down), .go(go), .early(early),
         .waiting(waiting), .result(result), .best(best), .record(record));

    assign led = {10{go}};               // ten copies of the same wire

    reg [3:0] dim = 0;
    always @(posedge clk) dim <= dim + 1;
    assign red   = early & (dim == 0);
    assign green = record & ~waiting & ~go & ~early & (dim == 0);
    assign blue  = 0;

    // What to show: the best time, nothing, or the result
    wire [15:0] digits = show_best          ? best :
                         (waiting | early)  ? 16'hFFFF :     // F is dark
                                              result;
    assign dp = 1;
    display #(.TURN(TURN)) my_display (.clk(clk), .digits(digits), .an(an), .seg(seg));
endmodule

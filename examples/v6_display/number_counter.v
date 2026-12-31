// BTN0 counts, BTN1 goes back to 0, SW0 counts by itself.
module number_counter #(
    parameter STEADY = 1_000_000,    // 10 ms, for the buttons
    parameter TURN   = 100_000,      // 1 ms for each digit
    parameter STEP   = 10_000_000    // 0.1 second, for counting by itself
)(
    input  wire       clk,
    input  wire       btn_count,
    input  wire       btn_clear,
    input  wire       sw_auto,
    output wire [3:0] an,
    output wire [6:0] seg,
    output wire       dp
);
    assign dp = 1;                   // the points stay off

    wire press, clear, running;
    button #(.STEADY(STEADY)) b0 (.clk(clk), .pin(btn_count), .level(),        .pressed(press));
    button #(.STEADY(STEADY)) b1 (.clk(clk), .pin(btn_clear), .level(clear),   .pressed());
    button #(.STEADY(STEADY)) s0 (.clk(clk), .pin(sw_auto),   .level(running), .pressed());

    // One tick every tenth of a second
    reg [23:0] wait_count = 0;
    wire step = (wait_count == STEP - 1);
    always @(posedge clk)
        if (step) wait_count <= 0;
        else      wait_count <= wait_count + 1;

    wire add = press | (running & step);

    // Four digits in a row. Each one tells the next one when to count
    wire [15:0] digits;
    wire c0, c1, c2;
    decimal_digit ones      (.clk(clk), .clear(clear), .add(add), .value(digits[3:0]),   .carry(c0));
    decimal_digit tens      (.clk(clk), .clear(clear), .add(c0),  .value(digits[7:4]),   .carry(c1));
    decimal_digit hundreds  (.clk(clk), .clear(clear), .add(c1),  .value(digits[11:8]),  .carry(c2));
    decimal_digit thousands (.clk(clk), .clear(clear), .add(c2),  .value(digits[15:12]), .carry());

    display #(.TURN(TURN)) my_display (.clk(clk), .digits(digits), .an(an), .seg(seg));
endmodule

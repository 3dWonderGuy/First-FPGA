// The lock with its buttons, lights and a counter for wrong tries.
module lock_top #(
    parameter STEADY = 1_000_000,
    parameter PAUSE  = 100_000_000,
    parameter TURN   = 100_000
)(
    input  wire       clk,
    input  wire [3:0] btn,
    output wire [3:0] led,               // LD0 to LD3: right presses
    output wire       red,               // the colour light LD10
    output wire       green,
    output wire       blue,
    output wire [3:0] an,
    output wire [6:0] seg,
    output wire       dp
);
    wire [3:0] keys;
    button #(.STEADY(STEADY)) b0 (.clk(clk), .pin(btn[0]), .level(), .pressed(keys[0]));
    button #(.STEADY(STEADY)) b1 (.clk(clk), .pin(btn[1]), .level(), .pressed(keys[1]));
    button #(.STEADY(STEADY)) b2 (.clk(clk), .pin(btn[2]), .level(), .pressed(keys[2]));
    button #(.STEADY(STEADY)) b3 (.clk(clk), .pin(btn[3]), .level(), .pressed(keys[3]));

    wire open, wrong;
    lock #(.PAUSE(PAUSE)) my_lock
        (.clk(clk), .keys(keys), .progress(led), .open(open), .wrong(wrong));

    // The colour light is very bright, so it is on for only 1 of 16 ticks
    reg [3:0] dim = 0;
    always @(posedge clk) dim <= dim + 1;
    assign red   = wrong & (dim == 0);
    assign green = open  & (dim == 0);
    assign blue  = 0;

    // Count the wrong tries. Opening the lock sets them back to 0
    reg wrong_before = 0;
    always @(posedge clk) wrong_before <= wrong;
    wire new_mistake = wrong & ~wrong_before;

    wire [3:0] tries;
    decimal_digit count_tries (.clk(clk), .clear(open), .add(new_mistake), .value(tries), .carry());

    // 15 is not in the table of the display, so these three digits stay dark
    assign dp = 1;
    display #(.TURN(TURN)) my_display
        (.clk(clk), .digits({4'd15, 4'd15, 4'd15, tries}), .an(an), .seg(seg));
endmodule

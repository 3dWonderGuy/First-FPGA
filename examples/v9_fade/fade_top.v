// Brightness by hand on LD0, two ways to breathe on LD4 and LD5, a rainbow on LD10.
module fade_top #(
    parameter STEP  = 100,
    parameter SLOW  = 1_000_000,
    parameter SPEED = 500_000
)(
    input  wire       clk,
    input  wire [7:0] sw,                // SW0 to SW7: the brightness of LD0
    output wire       by_hand,           // LD0
    output wire       full,              // LD1, to compare
    output wire       plain,             // LD4
    output wire       smooth,            // LD5
    output wire       red,               // LD10
    output wire       green,
    output wire       blue
);
    // 1. By hand
    dimmer #(.STEP(STEP)) d_hand (.clk(clk), .level(sw), .out(by_hand));
    assign full = 1;

    // 2. Breathing, plain and corrected for your eye
    wire [7:0] level;
    breathe #(.SPEED(SLOW)) my_breathe (.clk(clk), .level(level));

    reg [15:0] square = 0;               // small numbers become much smaller
    always @(posedge clk)
        square <= level * level;         // multiplying is slow, so it gets a whole tick
    dimmer #(.STEP(STEP)) d_plain  (.clk(clk), .level(level),        .out(plain));
    dimmer #(.STEP(STEP)) d_smooth (.clk(clk), .level(square[15:8]), .out(smooth));

    // 3. Rainbow. This light is very bright, so use only a quarter
    wire [7:0] r, g, b;
    rainbow #(.SPEED(SPEED)) my_rainbow (.clk(clk), .red(r), .green(g), .blue(b));

    reg [15:0] r2 = 0, g2 = 0, b2 = 0;
    always @(posedge clk) begin
        r2 <= r * r;
        g2 <= g * g;
        b2 <= b * b;
    end
    dimmer #(.STEP(STEP)) d_red   (.clk(clk), .level({2'b00, r2[15:10]}), .out(red));
    dimmer #(.STEP(STEP)) d_green (.clk(clk), .level({2'b00, g2[15:10]}), .out(green));
    dimmer #(.STEP(STEP)) d_blue  (.clk(clk), .level({2'b00, b2[15:10]}), .out(blue));
endmodule

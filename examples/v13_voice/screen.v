// Sends a picture of 640 x 480 dots to an HDMI screen, 60 times a second.
// It says which dot is next (x, y), and you answer with the colour. Use it in any project.
module screen (
    input  wire       clk,               // 100 MHz
    output wire       dot,               // 25 MHz: one tick for each dot. Use it as your clock
    output reg  [9:0] x = 0,             // 0 to 639 from left to right (up to 799 in the pause)
    output reg  [9:0] y = 0,             // 0 to 479 from top to bottom (up to 524 in the pause)
    output wire       new_picture,       // 1 for one tick after each picture
    input  wire [7:0] red,               // the colour of the dot at x, y
    input  wire [7:0] green,
    input  wire [7:0] blue,
    output wire       hdmi_clk_p,
    output wire       hdmi_clk_n,
    output wire [2:0] hdmi_d_p,
    output wire [2:0] hdmi_d_n
);
    // 1. Clocks: 25 MHz is one tick per dot. 125 MHz sends the bits, two per tick
    wire fb, dot_raw, bit_raw, fast, ready;
    MMCME2_BASE #(
        .CLKIN1_PERIOD(10.0), .CLKFBOUT_MULT_F(10.0),
        .CLKOUT0_DIVIDE_F(8.0), .CLKOUT1_DIVIDE(40)
    ) clocks (
        .CLKIN1(clk), .CLKFBIN(fb), .CLKFBOUT(fb), .CLKOUT0(bit_raw), .CLKOUT1(dot_raw),
        .LOCKED(ready), .PWRDWN(1'b0), .RST(1'b0)
    );
    BUFG b0 (.I(dot_raw), .O(dot));
    BUFG b1 (.I(bit_raw), .O(fast));

    reg [7:0] wake = 8'hFF;              // hold the senders until the clocks are steady
    always @(posedge dot or negedge ready)
        if (!ready) wake <= 8'hFF;
        else        wake <= {wake[6:0], 1'b0};

    // 2. Go through all dots, line by line. 800 x 525 steps, but only 640 x 480 are visible
    always @(posedge dot)
        if (x == 799) begin
            x <= 0;
            y <= (y == 524) ? 0 : y + 1;
        end else
            x <= x + 1;
    assign new_picture = (x == 0) && (y == 480);

    // 3. Take the colour, and tell the screen where lines and pictures end
    reg [7:0] r = 0, g = 0, b = 0;
    reg visible = 0, hsync = 1, vsync = 1;
    always @(posedge dot) begin
        {r, g, b} <= {red, green, blue};
        visible   <= (x < 640) && (y < 480);
        hsync     <= ~(x >= 656 && x < 752);
        vsync     <= ~(y >= 490 && y < 492);
    end

    // 4. Turn 8 bits into 10, and send them one after another
    wire [9:0] code_b, code_g, code_r;
    tmds_encode eb (.clk(dot), .colour(b), .control({vsync, hsync}), .visible(visible), .out(code_b));
    tmds_encode eg (.clk(dot), .colour(g), .control(2'b00),          .visible(visible), .out(code_g));
    tmds_encode er (.clk(dot), .colour(r), .control(2'b00),          .visible(visible), .out(code_r));

    tmds_send s0 (.dot(dot), .fast(fast), .reset(wake[7]), .code(code_b), .p(hdmi_d_p[0]), .n(hdmi_d_n[0]));
    tmds_send s1 (.dot(dot), .fast(fast), .reset(wake[7]), .code(code_g), .p(hdmi_d_p[1]), .n(hdmi_d_n[1]));
    tmds_send s2 (.dot(dot), .fast(fast), .reset(wake[7]), .code(code_r), .p(hdmi_d_p[2]), .n(hdmi_d_n[2]));
    tmds_send sc (.dot(dot), .fast(fast), .reset(wake[7]), .code(10'b0000011111), .p(hdmi_clk_p), .n(hdmi_clk_n));
endmodule

// Draws 640 x 480 dots, 60 times a second, and sends them to an HDMI screen.
module hdmi_picture (
    input  wire        clk,        // 100 MHz
    input  wire [31:0] control,    // [9:0] x, [19:10] y, [27:20] colour RRRGGGBB, [31] 1 = square
    output wire [31:0] status,     // [0] screen plugged in, [1] clocks ready, [31:16] pictures sent
    input  wire        hdmi_hpd,
    (* X_INTERFACE_IGNORE = "true" *) output wire       hdmi_clk_p,
    (* X_INTERFACE_IGNORE = "true" *) output wire       hdmi_clk_n,
    (* X_INTERFACE_IGNORE = "true" *) output wire [2:0] hdmi_d_p,
    (* X_INTERFACE_IGNORE = "true" *) output wire [2:0] hdmi_d_n
);
    // 1. Clocks: 25 MHz is one tick per dot. 125 MHz sends the bits, two per tick.
    wire fb, dot_raw, bit_raw, dot, fast, ready;
    MMCME2_BASE #(
        .CLKIN1_PERIOD(10.0), .CLKFBOUT_MULT_F(10.0),
        .CLKOUT0_DIVIDE_F(8.0), .CLKOUT1_DIVIDE(40)
    ) clocks (
        .CLKIN1(clk), .CLKFBIN(fb), .CLKFBOUT(fb), .CLKOUT0(bit_raw), .CLKOUT1(dot_raw),
        .LOCKED(ready), .PWRDWN(1'b0), .RST(1'b0)
    );
    BUFG b0 (.I(dot_raw), .O(dot));
    BUFG b1 (.I(bit_raw), .O(fast));

    reg [7:0] wake = 8'hFF;                     // hold the senders until the clocks are steady
    always @(posedge dot or negedge ready)
        if (!ready) wake <= 8'hFF;
        else        wake <= {wake[6:0], 1'b0};
    wire reset = wake[7];

    // 2. Where are we? 800 x 525 steps. Only 640 x 480 are visible, the rest is a pause.
    reg [9:0] h = 0, v = 0;
    reg [15:0] frames = 0;
    always @(posedge dot)
        if (h == 799) begin
            h <= 0;
            if (v == 524) begin
                v      <= 0;
                frames <= frames + 1;
            end else
                v <= v + 1;
        end else
            h <= h + 1;

    // 3. Take the new position only between two pictures, so the square never tears
    reg [31:0] c0 = 0, c1 = 0, now = 0;
    always @(posedge dot) begin
        c0 <= control;
        c1 <= c0;
        if (v == 500 && h == 0) now <= c1;
    end

    // 4. Which colour is this dot?
    wire in_square = h >= now[9:0]   && h < now[9:0]   + 40
                  && v >= now[19:10] && v < now[19:10] + 40;
    wire edge_line = h == 0 || h == 639 || v == 0 || v == 479;
    wire [2:0] bar = h / 80;                    // eight bars, 80 dots each
    reg [7:0] r = 0, g = 0, b = 0;
    reg visible = 0, hsync = 1, vsync = 1;
    always @(posedge dot) begin
        visible <= h < 640 && v < 480;
        hsync   <= ~(h >= 656 && h < 752);      // tells the screen: next line
        vsync   <= ~(v >= 490 && v < 492);      // tells the screen: next picture
        if (!now[31])
            {r, g, b} <= {{8{~bar[1]}}, {8{~bar[2]}}, {8{~bar[0]}}};
        else if (in_square)
            {r, g, b} <= {{now[27:25], now[27:25], now[27:26]},
                          {now[24:22], now[24:22], now[24:23]}, {4{now[21:20]}}};
        else if (edge_line)
            {r, g, b} <= 24'hFFFFFF;
        else
            {r, g, b} <= 24'h000020;
    end

    // 5. Encode, then send ten bits per dot. Blue also carries the two sync signals.
    wire [9:0] code [0:2];
    tmds_encode eb (.clk(dot), .colour(b), .control({vsync, hsync}), .visible(visible), .out(code[0]));
    tmds_encode eg (.clk(dot), .colour(g), .control(2'b00),          .visible(visible), .out(code[1]));
    tmds_encode er (.clk(dot), .colour(r), .control(2'b00),          .visible(visible), .out(code[2]));

    tmds_send s0 (.dot(dot), .fast(fast), .reset(reset), .code(code[0]), .p(hdmi_d_p[0]), .n(hdmi_d_n[0]));
    tmds_send s1 (.dot(dot), .fast(fast), .reset(reset), .code(code[1]), .p(hdmi_d_p[1]), .n(hdmi_d_n[1]));
    tmds_send s2 (.dot(dot), .fast(fast), .reset(reset), .code(code[2]), .p(hdmi_d_p[2]), .n(hdmi_d_n[2]));
    // The clock wire is just five ones and five zeros
    tmds_send sc (.dot(dot), .fast(fast), .reset(reset), .code(10'b0000011111), .p(hdmi_clk_p), .n(hdmi_clk_n));

    // 6. News for the C program
    reg [31:0] st0 = 0, st1 = 0;
    always @(posedge clk) begin
        st0 <= {frames, 14'b0, ready, hdmi_hpd};
        st1 <= st0;
    end
    assign status = st1;
endmodule

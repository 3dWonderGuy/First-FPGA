// Step 2: sky, ground, and a yellow box. The switches choose how high it is.
module step2_box (
    input  wire        clk,
    input  wire [11:0] sw,
    output wire        hdmi_clk_p, hdmi_clk_n,
    output wire [2:0]  hdmi_d_p, hdmi_d_n
);
    wire dot, new_picture;
    wire [9:0] x, y;
    reg [7:0] red, green, blue;
    screen my_screen
        (.clk(clk), .dot(dot), .x(x), .y(y), .new_picture(new_picture),
         .red(red), .green(green), .blue(blue),
         .hdmi_clk_p(hdmi_clk_p), .hdmi_clk_n(hdmi_clk_n), .hdmi_d_p(hdmi_d_p), .hdmi_d_n(hdmi_d_n));

    wire [9:0] bird_y = {1'b0, sw[8:0]};                       // 0 is at the top

    // Questions about the dot at x, y. Each answer is yes (1) or no (0)
    wire on_bird   = (x >= 150) && (x < 184) && (y >= bird_y) && (y < bird_y + 24);
    wire on_ground = (y >= 430);

    // From the back to the front: the last line that fits wins
    always @(*) begin
        {red, green, blue} = 24'h70C5CE;                       // sky
        if (on_ground) {red, green, blue} = 24'hDED895;
        if (on_bird)   {red, green, blue} = 24'hFAD21E;
    end
endmodule

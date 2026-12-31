// Step 1: the screen asks for a colour at x, y, and we answer.
module step1_colours (
    input  wire        clk,
    input  wire [11:0] sw,
    output wire        hdmi_clk_p, hdmi_clk_n,
    output wire [2:0]  hdmi_d_p, hdmi_d_n
);
    wire dot, new_picture;
    wire [9:0] x, y;
    wire [7:0] red, green, blue;
    screen my_screen
        (.clk(clk), .dot(dot), .x(x), .y(y), .new_picture(new_picture),
         .red(red), .green(green), .blue(blue),
         .hdmi_clk_p(hdmi_clk_p), .hdmi_clk_n(hdmi_clk_n), .hdmi_d_p(hdmi_d_p), .hdmi_d_n(hdmi_d_n));

    assign red   = x[7:0];               // more red towards the right, again after 256 dots
    assign green = y[7:0];               // more green towards the bottom
    assign blue  = sw[7:0];              // you choose the blue
endmodule

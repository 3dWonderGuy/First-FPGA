// A photo on an HDMI screen, with five switches as filters.
module photo_top (
    input  wire       clk,
    input  wire [4:0] sw,
    output wire       hdmi_clk_p,
    output wire       hdmi_clk_n,
    output wire [2:0] hdmi_d_p,
    output wire [2:0] hdmi_d_n
);
    wire dot;
    wire [9:0] x, y;
    wire [7:0] red, green, blue;
    screen my_screen
        (.clk(clk), .dot(dot), .x(x), .y(y), .new_picture(),
         .red(red), .green(green), .blue(blue),
         .hdmi_clk_p(hdmi_clk_p), .hdmi_clk_n(hdmi_clk_n), .hdmi_d_p(hdmi_d_p), .hdmi_d_n(hdmi_d_n));

    // Two flip-flops for each switch, as in V5
    (* ASYNC_REG = "TRUE" *) reg [4:0] first = 0, second = 0;
    always @(posedge dot) begin
        first  <= sw;
        second <= first;
    end

    photo my_photo (.clk(dot), .x(x), .y(y), .sw(second), .red(red), .green(green), .blue(blue));
endmodule

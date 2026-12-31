// Step 3: a pipe with a gap. It moves by itself.
module step3_pipe (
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

    wire [9:0] bird_y = {1'b0, sw[8:0]};

    // The pipe moves 3 dots after each picture. We count its left side + 72,
    // so that it can leave the screen on the left without a negative number
    reg [9:0] pipe_x = 712;
    always @(posedge dot)
        if (new_picture) pipe_x <= (pipe_x < 3) ? 712 : pipe_x - 3;

    wire [10:0] across  = {1'b0, x} + 72 - pipe_x;             // 0 to 67 on the pipe
    wire        in_gap  = (y >= 150) && (y < 280);
    wire        on_pipe = (across < 68) && !in_gap;

    wire on_bird   = (x >= 150) && (x < 184) && (y >= bird_y) && (y < bird_y + 24);
    wire on_ground = (y >= 430);

    always @(*) begin
        {red, green, blue} = 24'h70C5CE;                       // sky
        if (on_pipe)   {red, green, blue} = 24'h74BF2E;
        if (on_ground) {red, green, blue} = 24'hDED895;
        if (on_bird)   {red, green, blue} = 24'hFAD21E;
    end
endmodule

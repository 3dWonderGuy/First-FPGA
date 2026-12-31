// Step 5: the finished painter. The switches play the processor.
module step5_painter (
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

    // One pipe moves, the other two wait far outside on the right
    reg [9:0] pipe_x = 712;
    reg [5:0] pictures = 0;
    always @(posedge dot)
        if (new_picture) begin
            pictures <= pictures + 1;
            pipe_x   <= (pipe_x < 3) ? 712 : pipe_x - 3;
        end
    wire [8:0] gap_top    = 150;
    wire [7:0] gap_height = 130;

    flappy_paint my_paint
        (.x(x), .y(y), .bird_y(sw[8:0]), .wing({1'b0, pictures[3]}),
         .pipe0({gap_height, gap_top, pipe_x}), .pipe1(27'd1023), .pipe2(27'd1023),
         .scroll(5'd0), .night(sw[11]), .letter(1'b0), .shadow(1'b0),
         .red(red), .green(green), .blue(blue));
endmodule

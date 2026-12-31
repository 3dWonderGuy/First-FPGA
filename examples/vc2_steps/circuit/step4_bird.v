// Step 4: a real bird from a table, instead of the yellow box.
module step4_bird (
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

    // The wing: a new picture of the bird after every 8 pictures of the screen
    reg [2:0] waited = 0;
    reg [1:0] wing = 0;
    always @(posedge dot)
        if (new_picture) begin
            waited <= waited + 1;
            if (waited == 7) wing <= (wing == 2) ? 0 : wing + 1;
        end

    // Where are we inside the bird? Without the lowest bit, each dot of the table
    // is used twice in each direction, so the bird gets twice as big
    wire [9:0] bx = x - 150;
    wire [9:0] by = y - bird_y;
    wire [3:0] bird_dot;                                       // 0 means: nothing here
    bird my_bird (.wing(wing), .row(by[4:1]), .column(bx[5:1]), .dot(bird_dot));

    wire on_bird   = (bx < 34) && (by < 24) && (bird_dot != 0);
    wire on_ground = (y >= 430);

    always @(*) begin
        {red, green, blue} = 24'h70C5CE;                       // sky
        if (on_ground) {red, green, blue} = 24'hDED895;
        if (on_bird)
            case (bird_dot)
                1:       {red, green, blue} = 24'h382818;      // black line
                2:       {red, green, blue} = 24'hFAD21E;      // yellow
                3:       {red, green, blue} = 24'hFFFFFF;      // white
                4:       {red, green, blue} = 24'hF09020;      // orange
                default: {red, green, blue} = 24'hF04A28;      // red
            endcase
    end
endmodule

// Shows how to use every reusable block. It is only for looking things up, not for the board.
module all_blocks (
    input  wire clk, input wire btn, input wire mic_data,
    output wire light, output wire [3:0] an, output wire [6:0] seg,
    output wire mic_clk, output wire audio,
    output wire hdmi_clk_p, output wire hdmi_clk_n, output wire [2:0] hdmi_d_p, output wire [2:0] hdmi_d_n
);
    // --8<-- [start:button]
    wire level, pressed;
    button my_button (.clk(clk), .pin(btn), .level(level), .pressed(pressed));

    reg [7:0] count = 0;
    always @(posedge clk)
        if (pressed) count <= count + 1;
    // --8<-- [end:button]

    // --8<-- [start:display]
    wire [15:0] digits;                              // 16'h1234 shows 1234
    display my_display (.clk(clk), .digits(digits), .an(an), .seg(seg));
    // --8<-- [end:display]

    // --8<-- [start:decimal_digit]
    wire carry;
    decimal_digit ones (.clk(clk), .clear(1'b0), .add(pressed), .value(digits[3:0]), .carry(carry));
    decimal_digit tens (.clk(clk), .clear(1'b0), .add(carry),   .value(digits[7:4]), .carry());
    assign digits[15:8] = 8'hFF;                     // F keeps a digit dark
    // --8<-- [end:decimal_digit]

    // --8<-- [start:digits]
    wire [19:0] five_digits;
    digits my_digits (.number(16'd4095), .out(five_digits));     // gives 20'h04095
    // --8<-- [end:digits]

    // --8<-- [start:dimmer]
    dimmer my_light (.clk(clk), .level(8'd64), .out(light));     // about a quarter of the light
    // --8<-- [end:dimmer]

    // --8<-- [start:memory]
    wire stored;
    memory #(.BITS(13)) my_memory
        (.clk(clk), .write(pressed), .address({5'd0, count}), .in(level), .out(stored));
    // --8<-- [end:memory]

    // --8<-- [start:screen]
    wire dot, new_picture;
    wire [9:0] x, y;
    wire [7:0] red = (x < 320) ? 8'hFF : 8'h00;      // the left half is red
    screen my_screen
        (.clk(clk), .dot(dot), .x(x), .y(y), .new_picture(new_picture),
         .red(red), .green(8'h00), .blue(8'h00),
         .hdmi_clk_p(hdmi_clk_p), .hdmi_clk_n(hdmi_clk_n), .hdmi_d_p(hdmi_d_p), .hdmi_d_n(hdmi_d_n));
    // --8<-- [end:screen]

    // --8<-- [start:sound]
    wire signed [15:0] sample;
    wire ready;
    microphone my_microphone (.clk(dot), .mic_clk(mic_clk), .mic_data(mic_data), .sample(sample), .ready(ready));
    speaker my_speaker (.clk(dot), .level(sample), .audio(audio));
    // --8<-- [end:sound]
endmodule

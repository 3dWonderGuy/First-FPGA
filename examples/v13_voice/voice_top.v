// Connects the microphone, the memory, the speaker and the screen.
module voice_top (
    input  wire       clk,
    input  wire       btn_record,        // BTN0
    input  wire       btn_play,          // BTN1
    input  wire       sw_backwards,      // SW0
    input  wire       sw_slowly,         // SW1
    output wire       recording,         // LD1
    output wire       playing,           // LD2
    output wire       mic_clk,
    input  wire       mic_data,
    output wire       audio,
    output wire       hdmi_clk_p,
    output wire       hdmi_clk_n,
    output wire [2:0] hdmi_d_p,
    output wire [2:0] hdmi_d_n
);
    // The screen makes the clock 'dot', and everything else uses it
    wire dot;
    wire [9:0] x, y;
    wire [7:0] red, green, blue;
    screen my_screen
        (.clk(clk), .dot(dot), .x(x), .y(y), .new_picture(),
         .red(red), .green(green), .blue(blue),
         .hdmi_clk_p(hdmi_clk_p), .hdmi_clk_n(hdmi_clk_n), .hdmi_d_p(hdmi_d_p), .hdmi_d_n(hdmi_d_n));

    wire record, play, backwards, slowly;
    button #(.STEADY(250_000)) b0 (.clk(dot), .pin(btn_record),   .level(),          .pressed(record));
    button #(.STEADY(250_000)) b1 (.clk(dot), .pin(btn_play),     .level(),          .pressed(play));
    button #(.STEADY(250_000)) s0 (.clk(dot), .pin(sw_backwards), .level(backwards), .pressed());
    button #(.STEADY(250_000)) s1 (.clk(dot), .pin(sw_slowly),    .level(slowly),    .pressed());

    wire signed [15:0] sample, level;
    wire ready;
    microphone my_microphone
        (.clk(dot), .mic_clk(mic_clk), .mic_data(mic_data), .sample(sample), .ready(ready));
    voice my_voice
        (.clk(dot), .record(record), .play(play), .backwards(backwards), .slowly(slowly),
         .sample(sample), .ready(ready), .level(level), .recording(recording), .playing(playing),
         .x(x), .y(y), .red(red), .green(green), .blue(blue));
    speaker my_speaker (.clk(dot), .level(level), .audio(audio));
endmodule

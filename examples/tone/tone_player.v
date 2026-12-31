// Plays one note on the headphone output.
//
// The pin can only be 0 or 1. We switch it millions of times a second, and
// the average is the sound: half ones = silence, more ones = high, fewer = low.
module tone_player (
    input  wire        clk,        // 100 MHz
    input  wire [31:0] control,    // [19:0] pitch, [27:20] volume, 0 = silent
    output wire [31:0] status,     // [15:0] counts the waves played
    (* X_INTERFACE_IGNORE = "true" *)
    output reg         audio_l = 0,
    (* X_INTERFACE_IGNORE = "true" *)
    output reg         audio_r = 0
);
    // 1. Where are we in the wave? Take a step 97,656 times a second.
    //    A bigger step gets around the wave faster: a higher note.
    //    Waves per second = pitch * 97656.25 / 16777216
    reg [9:0]  div   = 0;
    reg [23:0] place = 0;
    wire       next  = (div == 0);
    always @(posedge clk) begin
        div <= div + 1;
        if (next) place <= place + control[19:0];
    end

    // 2. Look up the height of the wave. The table has only the first quarter
    //    of a sine wave. The other three are the same shape, turned around.
    localparam [64*16-1:0] QUARTER = {      // the last entry comes first
        16'h7FFD, 16'h7FE9, 16'h7FC1, 16'h7F86, 16'h7F37, 16'h7ED5, 16'h7E5F, 16'h7DD5,
        16'h7D39, 16'h7C88, 16'h7BC5, 16'h7AEE, 16'h7A05, 16'h7909, 16'h77FA, 16'h76D8,
        16'h75A5, 16'h745F, 16'h7307, 16'h719D, 16'h7022, 16'h6E96, 16'h6CF8, 16'h6B4A,
        16'h698B, 16'h67BC, 16'h65DD, 16'h63EE, 16'h61F0, 16'h5FE3, 16'h5DC7, 16'h5B9C,
        16'h5964, 16'h571D, 16'h54C9, 16'h5268, 16'h4FFB, 16'h4D81, 16'h4AFB, 16'h4869,
        16'h45CD, 16'h4325, 16'h4073, 16'h3DB8, 16'h3AF2, 16'h3824, 16'h354D, 16'h326E,
        16'h2F87, 16'h2C99, 16'h29A3, 16'h26A8, 16'h23A6, 16'h209F, 16'h1D93, 16'h1A82,
        16'h176E, 16'h1455, 16'h113A, 16'h0E1C, 16'h0AFB, 16'h07D9, 16'h04B6, 16'h0192
    };
    wire [5:0] index = place[22] ? ~place[21:16] : place[21:16];
    reg signed [16:0] height = 0;
    always @(posedge clk)
        height <= place[23] ? -$signed({1'b0, QUARTER[index*16 +: 16]})
                            :  $signed({1'b0, QUARTER[index*16 +: 16]});

    // 3. Volume. Change it slowly: a sudden jump makes a click.
    reg [7:0] volume = 0;
    reg [3:0] slow   = 0;
    always @(posedge clk)
        if (next) begin
            slow <= slow + 1;
            if (slow == 0) begin
                if (volume < control[27:20]) volume <= volume + 1;
                if (volume > control[27:20]) volume <= volume - 1;
            end
        end
    reg signed [25:0] loud  = 0;
    reg        [15:0] level = 16'h8000;     // 8000 is the middle: silence
    always @(posedge clk) begin
        loud  <= height * $signed({1'b0, volume});
        level <= 16'h8000 + loud[23:8];
    end

    // 4. Turn the level into ones and zeros, 6.25 million a second. Keep adding.
    //    Each time the sum runs over, send a 1. A high level runs over more often.
    reg [15:0] sum = 0;
    always @(posedge clk)
        if (div[3:0] == 0) begin
            {audio_l, sum} <= sum + level;
        end
    always @(posedge clk) audio_r <= audio_l;   // the same sound in both ears

    // 5. Count the waves, so C can check the note
    reg        old   = 0;
    reg [15:0] waves = 0;
    always @(posedge clk) begin
        old <= place[23];
        if (old && !place[23]) waves <= waves + 1;
    end
    assign status = {16'd0, waves};
endmodule

// Turns the ones and zeros of the microphone into 9766 numbers a second.
// clk must be 25 MHz.
module microphone #(
    parameter SLOW = 10                  // how slowly the average follows
)(
    input  wire               clk,
    output reg                mic_clk = 0,   // 2.5 MHz: the microphone needs our clock
    input  wire               mic_data,
    output reg signed  [15:0] sample = 0,    // the air pressure now. 0 is silence
    output reg                ready = 0      // 1 for one tick with each new sample
);
    // 1. Make the microphone's clock, and take one bit at each rising edge
    reg [2:0] div = 0;
    reg [1:0] sync = 0;
    reg       take = 0;
    always @(posedge clk) begin
        sync <= {sync[0], mic_data};
        take <= 0;
        if (div == 4) begin
            div     <= 0;
            mic_clk <= ~mic_clk;
            take    <= ~mic_clk;
        end else
            div <= div + 1;
    end

    // 2. Turn 256 bits into one number: three running sums, then three differences
    reg signed [25:0] s1 = 0, s2 = 0, s3 = 0, d0 = 0, d1 = 0, d2 = 0, raw = 0;
    reg [7:0] n = 0;
    reg       have_raw = 0;
    wire signed [25:0] diff1 = s3 - d0;
    wire signed [25:0] diff2 = diff1 - d1;
    always @(posedge clk) begin
        have_raw <= 0;
        if (take) begin
            s1 <= s1 + (sync[1] ? 1 : -1);
            s2 <= s2 + s1;
            s3 <= s3 + s2;
            n  <= n + 1;
            if (n == 255) begin
                d0 <= s3;
                d1 <= diff1;
                d2 <= diff2;
                raw      <= diff2 - d2;
                have_raw <= 1;
            end
        end
    end

    // 3. Subtract the slow average. Only the wobble is sound
    reg  signed [37:0] average = 0;
    wire signed [27:0] middle = average >>> SLOW;
    wire signed [27:0] wobble = raw - middle;
    wire signed [21:0] louder = wobble >>> 6;
    always @(posedge clk) begin
        ready <= have_raw;
        if (have_raw) begin
            average <= average + wobble;
            // Too loud for 16 bits? Then take the largest number there is
            sample  <= (louder >  32767) ?  32767 :
                       (louder < -32767) ? -32767 : louder;
        end
    end
endmodule

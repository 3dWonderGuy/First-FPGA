// How loud is it? Reads the microphone and gives one number about 38 times a second.
//
// The microphone sends only ones and zeros, 2.5 million a second.
// Many ones = high air pressure, many zeros = low, half and half = silence.
module sound_level (
    input  wire        clk,        // 100 MHz
    (* X_INTERFACE_IGNORE = "true" *)   // or Vivado thinks this is a system clock
    output reg         mic_clk = 0,// 2.5 MHz, the microphone needs our clock
    input  wire        mic_data,
    output wire [31:0] result      // [15:0] loudness, [31:16] counts up with each new one
);
    // 1. Make the microphone's clock, and take one bit at each rising edge
    reg [4:0] div = 0;
    reg [1:0] sync = 0;            // two steps, because the microphone is not in step with us
    reg       take = 0;
    always @(posedge clk) begin
        sync <= {sync[0], mic_data};
        take <= 0;
        if (div == 19) begin
            div     <= 0;
            mic_clk <= ~mic_clk;
            take    <= ~mic_clk;
        end else
            div <= div + 1;
    end

    // 2. Turn 64 single bits into one sample: three running sums, then three
    //    differences. This smooths much better than just counting the ones.
    reg signed [20:0] s1 = 0, s2 = 0, s3 = 0, d0 = 0, d1 = 0, d2 = 0;
    reg signed [20:0] sample = 0;
    reg [5:0] n = 0;
    reg       new_sample = 0;
    wire signed [20:0] diff1 = s3 - d0;
    wire signed [20:0] diff2 = diff1 - d1;
    always @(posedge clk) begin
        new_sample <= 0;
        if (take) begin
            s1 <= s1 + (sync[1] ? 21'sd1 : -21'sd1);
            s2 <= s2 + s1;
            s3 <= s3 + s2;
            n  <= n + 1;
            if (n == 63) begin
                d0 <= s3;
                d1 <= diff1;
                d2 <= diff2;
                sample     <= diff2 - d2;
                new_sample <= 1;
            end
        end
    end

    // 3. Find the slow average and subtract it. Only the wobble is sound.
    reg signed [30:0] average = 0;               // the average, times 1024
    wire signed [21:0] wobble = sample - (average >>> 10);
    wire [21:0] size = wobble[21] ? -wobble : wobble;

    // 4. Remember the largest wobble of 1024 samples, then start again
    reg [21:0] peak = 0;
    reg [9:0]  m = 0;
    reg [15:0] level = 0, count = 0;
    always @(posedge clk)
        if (new_sample) begin
            average <= average + wobble;
            m <= m + 1;
            if (m == 1023) begin
                level <= (peak >> 2) > 65535 ? 16'hFFFF : peak >> 2;
                count <= count + 1;
                peak  <= size;
            end else if (size > peak)
                peak <= size;
        end

    assign result = {count, level};
endmodule

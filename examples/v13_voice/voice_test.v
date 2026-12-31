// A made-up microphone hears a tone that gets quieter in the middle. Is it recorded,
// played and drawn correctly? A short memory (1024 samples) keeps the test short.
`timescale 1ns / 1ps
module voice_test;
    localparam N = 1024;
    reg clk = 0, record = 0, play = 0, backwards = 0, slowly = 0, mic_data = 0;
    wire mic_clk, ready, recording, playing, audio;
    wire signed [15:0] sample, level;
    reg  [9:0] x = 0, y = 0;
    wire [7:0] red, green, blue;
    reg signed [15:0] heard [0:N-1];
    reg signed [15:0] want;
    integer k, round, i, j, out, ticks, ones, waves = 0, high = 0, quiet = 0, wrong = 0;
    real    time_s, tone, error = 0, sum_level;

    microphone #(.SLOW(6)) my_microphone
        (.clk(clk), .mic_clk(mic_clk), .mic_data(mic_data), .sample(sample), .ready(ready));
    voice #(.BITS(10)) my_voice
        (.clk(clk), .record(record), .play(play), .backwards(backwards), .slowly(slowly),
         .sample(sample), .ready(ready), .level(level), .recording(recording), .playing(playing),
         .x(x), .y(y), .red(red), .green(green), .blue(blue));
    speaker my_speaker (.clk(clk), .level(level), .audio(audio));
    always #20 clk = ~clk;                               // 25 MHz

    // The microphone: a tone of 610 Hz at 5 % of full power, on top of a constant 3 %
    real power = 0.05;
    always @(negedge mic_clk) begin
        time_s   = $realtime * 1e-9;
        tone     = 0.03 + power * $sin(2 * 3.14159265 * 610.35 * time_s);
        mic_data = (error + tone >= 0);
        error    = error + tone - (mic_data ? 1.0 : -1.0);
    end

    task press(input r);
        begin
            @(negedge clk); if (r) record = 1; else play = 1;
            @(negedge clk); record = 0; play = 0;
        end
    endtask

    initial begin
        repeat (600) @(posedge ready);                   // let the average settle
        press(1);
        for (k = 0; k < N; k = k + 1) begin
            @(posedge ready); #1;
            if (k == N / 2) power = 0.0125;              // four times quieter
            heard[k] = sample;
            if (k > 0 && heard[k-1] < 0 && sample >= 0) waves = waves + 1;
            if (k < N / 2 && sample > high) high = sample;
            if (k > N / 2 + 20 && sample > quiet) quiet = sample;
        end
        repeat (5) @(negedge clk);
        if (recording) wrong = wrong + 1;
        $display("Recorded: %0d waves (64 expected), loudest %0d, then %0d", waves, high, quiet);
        if (waves < 63 || waves > 65) wrong = wrong + 1;
        if (high < 12300 || high > 13400 || quiet < 3000 || quiet > 3500) wrong = wrong + 1;

        // Play: forwards, backwards, slowly
        for (round = 0; round < 3; round = round + 1) begin
            backwards = (round == 1);
            slowly    = (round == 2);
            press(0);
            for (k = 0; k < N; k = k + 1) begin
                ticks = 0; ones = 0; sum_level = 0;
                repeat (5) @(negedge clk);
                want = heard[backwards ? N - 1 - k : k];
                want = (want * 2) >>> 2;                 // zoom is 1 for this loud tone
                if (!playing || level !== want) wrong = wrong + 1;
                // Do the ones and zeros on the pin have the right average?
                if (k == 100) begin
                    repeat (2000) begin @(negedge clk); ones = ones + audio; end
                    if (ones / 2000.0 - 0.5 - want / 65536.0 > 0.01 || ones / 2000.0 - 0.5 - want / 65536.0 < -0.01) wrong = wrong + 1;
                end
                @(posedge ready);
                if (slowly && k > 0) @(posedge ready);
                else if (slowly && !my_voice.half) @(posedge ready);
                if (k == 600 && round == 0) begin        // a picture while it plays
                    out = $fopen("playing.ppm", "w");
                    $fwrite(out, "P3\n640 480\n255\n");
                    force my_voice.ready = 0;            // hold the time
                    for (j = 0; j < 480; j = j + 1)
                        for (i = 0; i < 640; i = i + 1) begin
                            @(negedge clk) x = (i == 0) ? 799 : i - 1;
                            @(negedge clk) begin x = i; y = j; end
                            #1 $fwrite(out, "%0d %0d %0d\n", red, green, blue);
                        end
                    $fclose(out);
                    release my_voice.ready;
                    @(posedge ready);
                end
            end
            repeat (5) @(negedge clk);
            if (playing) wrong = wrong + 1;
        end
        $display("Played forwards, backwards and slowly: %0d wrong", wrong);
        $finish;
    end
endmodule

// Blinks one LED from the board's 100 MHz oscillator.
// counter[26] flips every 2^26 cycles (0.67 s): one blink per ~1.34 s.
module blink (
    input  wire clk,
    output wire led
);
    reg [26:0] counter = 27'd0;

    always @(posedge clk)
        counter <= counter + 1'b1;

    assign led = counter[26];
endmodule

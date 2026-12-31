// LD0 changes every half second. LD1 to LD4 show some bits of a free-running counter.
module blink #(
    parameter HALF = 50_000_000      // clock ticks in half a second, at 100 MHz
)(
    input  wire       clk,           // 100 million ticks per second
    output reg        slow = 0,      // LD0
    output wire [3:0] fast           // LD1 to LD4
);
    reg [25:0] count = 0;            // 26 bits can count to 67 million

    always @(posedge clk) begin      // at every tick of the clock:
        if (count == HALF - 1) begin
            count <= 0;              // half a second is over: start again
            slow  <= ~slow;          // and flip the light
        end else begin
            count <= count + 1;
        end
    end

    reg [24:0] ticks = 0;            // counts for ever, and wraps round to 0

    always @(posedge clk)
        ticks <= ticks + 1;

    assign fast[0] = ticks[24];      // about 3 blinks per second
    assign fast[1] = ticks[23];      // about 6
    assign fast[2] = ticks[22];      // about 12
    assign fast[3] = ticks[16];      // about 763: too fast to see
endmodule

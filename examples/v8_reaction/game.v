// The reaction game: wait for the light, then press as fast as you can.
module game #(
    parameter MS = 100_000               // clock ticks in one millisecond
)(
    input  wire        clk,
    input  wire        start,            // a clean press (10 ms late, but never double)
    input  wire        hit,              // the same press, but at once
    input  wire        down,             // the button is down right now
    output wire        go,               // the lights: press now!
    output wire        early,            // pressed too early
    output wire        waiting,
    output wire [15:0] result,           // milliseconds, as four digits
    output reg  [15:0] best = 16'h9999,
    output reg         record = 0        // the last game was the best one
);
    localparam IDLE = 0, WAIT = 1, GO = 2, DONE = 3, EARLY = 4;
    reg [2:0] state = IDLE;

    // One tick every millisecond
    reg [16:0] count = 0;
    wire ms = (count == MS - 1);
    always @(posedge clk)
        if (ms || start) count <= 0;
        else             count <= count + 1;

    // The surprise: this counter never stops. Nobody can press at an exact value
    reg [11:0] chance = 0;
    always @(posedge clk) chance <= chance + 1;

    reg [12:0] left = 0;                 // milliseconds still to wait
    wire rested  = (left == 0);
    wire starting = start && rested && (state == IDLE || state == DONE || state == EARLY);

    always @(posedge clk) begin
        if (ms && left != 0) left <= left - 1;

        case (state)
            IDLE, DONE, EARLY:
                if (starting) begin
                    state <= WAIT;
                    left  <= 1000 + chance;      // 1 to 5 seconds
                end
            WAIT:
                if (start) begin                 // pressed before the light
                    state <= EARLY;
                    left  <= 500;
                end else if (rested) begin
                    state <= down ? EARLY : GO;  // holding the button is cheating too
                    left  <= down ? 500 : 0;
                end
            GO:
                if (hit || (ms && result == 16'h9999)) begin
                    state  <= DONE;
                    left   <= 500;               // do not start again by accident
                    record <= (result < best);
                    if (result < best) best <= result;
                end
            default: state <= IDLE;
        endcase
    end

    assign go      = (state == GO);
    assign early   = (state == EARLY);
    assign waiting = (state == WAIT);

    // The stopwatch: four decimal digits, as in V6
    wire c0, c1, c2;
    wire add = go & ms & ~hit & (result != 16'h9999);
    decimal_digit d0 (.clk(clk), .clear(starting), .add(add), .value(result[3:0]),   .carry(c0));
    decimal_digit d1 (.clk(clk), .clear(starting), .add(c0),  .value(result[7:4]),   .carry(c1));
    decimal_digit d2 (.clk(clk), .clear(starting), .add(c1),  .value(result[11:8]),  .carry(c2));
    decimal_digit d3 (.clk(clk), .clear(starting), .add(c2),  .value(result[15:12]), .carry());
endmodule

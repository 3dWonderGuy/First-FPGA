// Records sound, plays it back, and draws it. 65,536 samples are 6.7 seconds.
module voice #(
    parameter BITS = 16
)(
    input  wire               clk,           // 25 MHz, the clock of the screen
    input  wire               record,        // 1 for one tick: start
    input  wire               play,
    input  wire               backwards,     // switches
    input  wire               slowly,
    input  wire signed [15:0] sample,        // from the microphone
    input  wire               ready,
    output wire signed [15:0] level,         // to the speaker
    output wire               recording,
    output wire               playing,
    input  wire [9:0]         x,             // the screen asks for a colour
    input  wire [9:0]         y,
    output reg  [7:0]         red,
    output reg  [7:0]         green,
    output reg  [7:0]         blue
);
    // 1. The states, as in V10. The microphone gives the rhythm for playing too
    localparam IDLE = 0, RECORD = 1, PLAY = 2;
    reg [1:0]      state = IDLE;
    reg [BITS-1:0] place = 0;
    reg            back = 0, half = 0;
    assign recording = (state == RECORD);
    assign playing   = (state == PLAY);
    wire next  = ready & (recording | (playing & (half | ~slowly)));
    wire start = (state == IDLE) & (record | play);

    always @(posedge clk) begin
        if (ready) half <= ~half;            // for half the speed: only every second time
        if (start) begin
            state <= record ? RECORD : PLAY;
            back  <= backwards & ~record;
            place <= 0;
        end else if (next) begin
            place <= place + 1;
            if (&place) state <= IDLE;       // all bits are 1: that was the last place
        end
    end

    wire [BITS-1:0] address = back ? ~place : place;     // turned round: from the end
    wire signed [15:0] stored;
    sound_memory #(.BITS(BITS)) my_memory
        (.clk(clk), .write(recording & ready), .address(address), .in(sample), .out(stored));

    // 2. How loud was the loudest sample? Then make everything 1, 2, 4, 8 or 16 times larger
    wire [14:0] size = sample[15] ? -sample : sample;
    reg  [14:0] loudest = 0;
    always @(posedge clk)
        if (start & record)                              loudest <= 0;
        else if (recording & ready && size > loudest)    loudest <= size;
    wire [2:0] zoom = loudest[14] ? 0 : loudest[13] ? 1 : loudest[12] ? 2 : loudest[11] ? 3 : 4;

    // A quarter of the full power is enough for headphones
    wire signed [15:0] zoomed = stored <<< zoom;
    assign level = playing ? zoomed >>> 2 : 0;

    // 3. The picture has 512 columns. Remember the loudest sample for each one
    reg  [14:0] tall [0:511];
    reg  [14:0] peak = 0;
    wire [14:0] now_peak = (size > peak) ? size : peak;
    wire [8:0]  now_column = address[BITS-1 -: 9];
    wire        column_done = &place[BITS-10:0];
    integer i;
    initial for (i = 0; i < 512; i = i + 1) tall[i] = 0;
    always @(posedge clk)
        if (start)                  peak <= 0;
        else if (recording & ready) peak <= column_done ? 0 : now_peak;

    wire [9:0] next_x = (x == 799) ? 0 : x + 1;          // ask early, as in V12
    wire [8:0] next_column = next_x - 64;
    reg  [14:0] t = 0;
    always @(posedge clk) begin
        if (recording & ready & column_done) tall[now_column] <= now_peak;
        t <= tall[next_column];
    end

    // 4. Paint
    wire [14:0] tz     = t << zoom;
    wire [7:0]  height = tz[14:8] + tz[14:9];            // at most 190
    wire [9:0]  away   = (y > 240) ? y - 240 : 240 - y;  // how far from the middle line
    wire [8:0]  column = x - 64;
    wire inside = (x >= 64) && (x < 576) && (away <= 200);
    wire shown  = !recording || (column < now_column);
    wire cursor = (state != IDLE) && (column == now_column);
    wire played = playing && (back ? column > now_column : column < now_column);
    wire light  = recording && (x >= 64) && (x < 84) && (y >= 10) && (y < 30);

    always @(*)
        if      (light)                              {red, green, blue} = 24'hFF0000;
        else if (!inside)                            {red, green, blue} = 24'h202020;
        else if (cursor)                             {red, green, blue} = 24'hFFFFFF;
        else if (shown && away <= height)            {red, green, blue} = played ? 24'hFFA000 : 24'h30D060;
        else                                         {red, green, blue} = 24'h000028;
endmodule

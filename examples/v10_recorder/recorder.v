// Records BTN0 and plays it back. SW0 up: records 10,000 times faster.
module recorder #(
    parameter MS     = 100_000,          // ticks in 1 ms: one sample when SW0 is down
    parameter FAST   = 10,               // ticks in 0.1 us: one sample when SW0 is up
    parameter STEADY = 1_000_000,
    parameter TURN   = 100_000,
    parameter BITS   = 13
)(
    input  wire       clk,
    input  wire       btn_tap,           // BTN0
    input  wire       btn_play,          // BTN1
    input  wire       sw_fast,           // SW0
    output wire       light,             // LD0: the button, or the recording
    output wire       recording,         // LD1
    output wire       playing,           // LD2
    output wire [3:0] an,
    output wire [6:0] seg,
    output wire       dp
);
    // BTN0 as it really is, with all its bounces. It only has to follow the clock
    (* ASYNC_REG = "TRUE" *) reg first = 0, second = 0;
    reg tap = 0;
    always @(posedge clk) begin
        first  <= btn_tap;
        second <= first;
        tap    <= second;
    end
    wire change = (second != tap);

    // A new press comes only after 10 ms of quiet. Everything else is bounce
    reg [19:0] quiet = 0;
    wire is_quiet = (quiet == STEADY - 1);
    always @(posedge clk)
        if (change)         quiet <= 0;
        else if (!is_quiet) quiet <= quiet + 1;
    wire new_press = change & second & is_quiet;

    wire play, fast;
    button #(.STEADY(STEADY)) b1 (.clk(clk), .pin(btn_play), .level(),     .pressed(play));
    button #(.STEADY(STEADY)) s0 (.clk(clk), .pin(sw_fast),  .level(fast), .pressed());

    // The states
    localparam IDLE = 0, RECORD = 1, PLAY = 2;
    reg [1:0]      state = IDLE;
    reg [16:0]     count = 0;            // ticks in this sample
    reg [BITS-1:0] place = 0;            // which sample
    reg            quick = 0;            // SW0 at the start of the recording

    wire start_record = (state == IDLE) & new_press;
    wire start_play   = (state == IDLE) & play & ~new_press;
    wire start        = start_record | start_play;
    wire [16:0] length = (state == RECORD && quick) ? FAST : MS;
    wire next = (state != IDLE) & (count == length - 1);
    wire last = (place == 2**BITS - 1);

    always @(posedge clk) begin
        if (start) begin
            state <= start_record ? RECORD : PLAY;
            count <= 0;
            place <= 0;
            if (start_record) quick <= fast;
        end else if (next) begin
            count <= 0;
            place <= place + 1;
            if (last) state <= IDLE;     // the memory is full, or everything was played
        end else
            count <= count + 1;
    end

    wire stored;
    memory #(.BITS(BITS)) my_memory
        (.clk(clk), .write(state == RECORD && count == 0), .address(place), .in(tap), .out(stored));

    assign recording = (state == RECORD);
    assign playing   = (state == PLAY);
    assign light     = playing ? stored : tap;

    // The display: the time while it runs, then the number of extra changes
    wire [15:0] time_digits;
    wire [7:0]  extra_digits;
    wire c0, c1, c2, e0;
    decimal_digit t0 (.clk(clk), .clear(start), .add(next), .value(time_digits[3:0]),   .carry(c0));
    decimal_digit t1 (.clk(clk), .clear(start), .add(c0),   .value(time_digits[7:4]),   .carry(c1));
    decimal_digit t2 (.clk(clk), .clear(start), .add(c1),   .value(time_digits[11:8]),  .carry(c2));
    decimal_digit t3 (.clk(clk), .clear(start), .add(c2),   .value(time_digits[15:12]), .carry());
    decimal_digit x0 (.clk(clk), .clear(start_record), .add(recording & change), .value(extra_digits[3:0]), .carry(e0));
    decimal_digit x1 (.clk(clk), .clear(start_record), .add(e0),                 .value(extra_digits[7:4]), .carry());

    assign dp = 1;
    display #(.TURN(TURN)) my_display
        (.clk(clk), .digits((state == IDLE) ? {8'hFF, extra_digits} : time_digits), .an(an), .seg(seg));
endmodule

// Opens only when the four buttons are pressed in the right order.
module lock #(
    parameter PAUSE = 100_000_000        // how long it stays red after a mistake: 1 second
)(
    input  wire       clk,
    input  wire [3:0] keys,              // one wire for each button, 1 for one tick per press
    output wire [3:0] progress,          // one light for each right press
    output wire       open,
    output wire       wrong
);
    // The secret code. A 1 marks the button: 4'b0010 is BTN1
    localparam KEY1 = 4'b0010;           // first  BTN1
    localparam KEY2 = 4'b1000;           // then   BTN3
    localparam KEY3 = 4'b0001;           // then   BTN0
    localparam KEY4 = 4'b0100;           // then   BTN2

    // The states: where are we?
    localparam LOCKED = 0;               // nothing right yet
    localparam ONE    = 1;               // one right press
    localparam TWO    = 2;
    localparam THREE  = 3;
    localparam OPEN   = 4;
    localparam WRONG  = 5;

    reg [2:0]  state = LOCKED;
    reg [26:0] timer = 0;

    wire any = (keys != 0);              // some button was pressed

    // The rules: how do we get from one state to the next?
    always @(posedge clk)
        case (state)
            LOCKED: if (any) state <= (keys == KEY1) ? ONE   : WRONG;
            ONE:    if (any) state <= (keys == KEY2) ? TWO   : WRONG;
            TWO:    if (any) state <= (keys == KEY3) ? THREE : WRONG;
            THREE:  if (any) state <= (keys == KEY4) ? OPEN  : WRONG;
            OPEN:   if (any) state <= LOCKED;             // any button closes it
            WRONG:  if (timer == PAUSE - 1) state <= LOCKED;
            default: state <= LOCKED;
        endcase

    // The timer runs only in the state WRONG
    always @(posedge clk)
        if (state == WRONG) timer <= timer + 1;
        else                timer <= 0;

    // The outputs: what do we show in each state?
    assign progress[0] = (state == ONE) || (state == TWO) || (state == THREE) || (state == OPEN);
    assign progress[1] = (state == TWO) || (state == THREE) || (state == OPEN);
    assign progress[2] = (state == THREE) || (state == OPEN);
    assign progress[3] = (state == OPEN);
    assign open        = (state == OPEN);
    assign wrong       = (state == WRONG);
endmodule

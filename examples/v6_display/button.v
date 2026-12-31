// Makes a clean signal from a push button. Use it in any project.
module button #(
    parameter STEADY = 1_000_000     // how long it must be steady: 10 ms at 100 MHz
)(
    input  wire clk,
    input  wire pin,                 // straight from the button
    output reg  level = 0,           // 1 as long as the button is held
    output wire pressed              // 1 for one single tick at each press
);
    // 1. Follow the clock: two flip-flops in a row
    (* ASYNC_REG = "TRUE" *) reg first = 0, second = 0;
    always @(posedge clk) begin
        first  <= pin;
        second <= first;
    end

    // 2. Believe a change only after it has been steady for a while
    reg [19:0] count = 0;
    always @(posedge clk) begin
        if (second == level)
            count <= 0;              // no change, or it bounced back: start again
        else if (count == STEADY - 1) begin
            level <= second;         // steady for long enough: believe it
            count <= 0;
        end else
            count <= count + 1;
    end

    // 3. Find the moment of the press: down now, but not one tick ago
    reg before = 0;
    always @(posedge clk)
        before <= level;
    assign pressed = level & ~before;
endmodule

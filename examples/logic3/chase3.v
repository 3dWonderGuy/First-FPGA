// Three LEDs, circuit logic only: one light moves LD0 -> LD1 -> LD2 -> LD0.
// No processor and no C code.
module chase3 #(
    parameter STEP = 25_000_000      // clock ticks per move: 0.25 s at 100 MHz
) (
    input  wire       clk,           // 100 MHz clock from the board
    output reg  [2:0] led = 3'b001
);
    reg [31:0] count = 0;

    always @(posedge clk) begin
        if (count == STEP - 1) begin
            count <= 0;
            led   <= {led[1:0], led[2]};   // move the light one place
        end else begin
            count <= count + 1;
        end
    end
endmodule

// Five LEDs: this circuit moves the light. The C program sets the speed by
// writing "step" (clock ticks per move) through an AXI GPIO block.
module chase5 (
    input  wire        clk,          // 100 MHz clock from the processor
    input  wire [31:0] step,         // from the C program; 0 = stand still
    output reg  [4:0]  led = 5'b00001
);
    reg [31:0] count = 0;

    always @(posedge clk) begin
        if (step == 0) begin
            count <= 0;
        end else if (count >= step - 1) begin
            count <= 0;
            led   <= {led[3:0], led[4]};   // move the light one place
        end else begin
            count <= count + 1;
        end
    end
endmodule

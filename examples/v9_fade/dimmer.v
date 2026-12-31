// Makes a light any brightness from 0 (off) to 255 (full). Use it in any project.
module dimmer #(
    parameter STEP = 100                 // 1 microsecond at 100 MHz
)(
    input  wire       clk,
    input  wire [7:0] level,             // how bright
    output reg        out = 0            // to the light
);
    reg [7:0] wait_count = 0;
    reg [7:0] count = 0;                 // 0 to 254, then again

    always @(posedge clk) begin
        if (wait_count == STEP - 1) begin
            wait_count <= 0;
            count <= (count == 254) ? 0 : count + 1;
        end else
            wait_count <= wait_count + 1;

        out <= (count < level);          // on for 'level' of the 255 steps
    end
endmodule

// Brightness for two colour LEDs. Each colour is 0 (off) to 255 (full).
module rgb_pwm (
    input  wire        clk,      // 100 MHz
    input  wire [31:0] colour_a, // 0x00RRGGBB for LD10
    input  wire [31:0] colour_b, // 0x00RRGGBB for LD11
    output reg  [2:0]  ld10,     // {red, green, blue}
    output reg  [2:0]  ld11
);
    reg [16:0] count = 0;
    wire [7:0] level = count[16:9];      // repeats about 760 times a second
    always @(posedge clk) begin
        count <= count + 1;
        ld10 <= {level < colour_a[23:16], level < colour_a[15:8], level < colour_a[7:0]};
        ld11 <= {level < colour_b[23:16], level < colour_b[15:8], level < colour_b[7:0]};
    end
endmodule

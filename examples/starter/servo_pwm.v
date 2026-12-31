// Four servo signals: one pulse every 20 ms. The length of the pulse is the angle.
module servo_pwm (
    input  wire        clk,      // 100 MHz
    input  wire [31:0] width_a,  // [15:0] servo 1, [31:16] servo 2, in microseconds
    input  wire [31:0] width_b,  // [15:0] servo 3, [31:16] servo 4. 0 = no pulse
    output reg  [3:0]  servo
);
    reg [6:0]  tick = 0;
    reg [14:0] us   = 0;
    reg [63:0] width = 0;                // copied once per frame, so no pulse is cut short
    integer i;
    always @(posedge clk) begin
        if (tick == 99) begin
            tick <= 0;
            if (us == 19_999) begin
                us    <= 0;
                width <= {width_b, width_a};
            end else
                us <= us + 1;
        end else
            tick <= tick + 1;
        // Never longer than 2.5 ms, so a wrong number cannot hold the servo on
        for (i = 0; i < 4; i = i + 1)
            servo[i] <= (us < width[i*16 +: 16]) && (us < 2500);
    end
endmodule

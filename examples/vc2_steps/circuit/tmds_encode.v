// Turns 8 bits of colour into the 10 bits that travel through an HDMI cable.
// Two goals: few changes (less radio noise) and as many ones as zeros over time.
module tmds_encode (
    input  wire       clk,
    input  wire [7:0] colour,
    input  wire [1:0] control,     // sent instead of colour outside the picture
    input  wire       visible,
    output reg  [9:0] out = 0
);
    // Step 1: chain the bits with XOR or XNOR, whichever gives fewer changes
    wire [3:0] ones = colour[0] + colour[1] + colour[2] + colour[3]
                    + colour[4] + colour[5] + colour[6] + colour[7];
    wire use_xnor = (ones > 4) || (ones == 4 && !colour[0]);
    wire [8:0] q;
    assign q[0] = colour[0];
    genvar i;
    generate
        for (i = 1; i < 8; i = i + 1) begin : chain
            assign q[i] = use_xnor ? ~(q[i-1] ^ colour[i]) : (q[i-1] ^ colour[i]);
        end
    endgenerate
    assign q[8] = ~use_xnor;

    // Step 2: flip the bits when we have sent too many ones or zeros so far
    wire signed [4:0] q_ones = q[0] + q[1] + q[2] + q[3] + q[4] + q[5] + q[6] + q[7];
    wire signed [4:0] extra  = (q_ones <<< 1) - 5'sd8;   // ones minus zeros
    reg  signed [4:0] balance = 0;

    always @(posedge clk)
        if (!visible) begin
            balance <= 0;
            case (control)
                2'b00: out <= 10'b1101010100;
                2'b01: out <= 10'b0010101011;
                2'b10: out <= 10'b0101010100;
                2'b11: out <= 10'b1010101011;
            endcase
        end else if (balance == 0 || extra == 0) begin
            out     <= {~q[8], q[8], q[8] ? q[7:0] : ~q[7:0]};
            balance <= q[8] ? balance + extra : balance - extra;
        end else if ((balance > 0) == (extra > 0)) begin
            out     <= {1'b1, q[8], ~q[7:0]};
            balance <= balance + (q[8] ? 5'sd2 : 5'sd0) - extra;
        end else begin
            out     <= {1'b0, q[8], q[7:0]};
            balance <= balance - (q[8] ? 5'sd0 : 5'sd2) + extra;
        end
endmodule

// Sends ten bits, one after another, lowest bit first, on a pair of wires.
// The chip has special parts for this next to each pin, called OSERDES.
// One holds eight bits, so two are joined.
module tmds_send (
    input  wire       dot, fast, reset,
    input  wire [9:0] code,
    output wire       p, n
);
    wire s1, s2, q;
    OSERDESE2 #(.DATA_RATE_OQ("DDR"), .DATA_RATE_TQ("SDR"), .DATA_WIDTH(10),
                .SERDES_MODE("MASTER"), .TRISTATE_WIDTH(1)) first (
        .OQ(q), .CLK(fast), .CLKDIV(dot), .RST(reset), .OCE(1'b1),
        .D1(code[0]), .D2(code[1]), .D3(code[2]), .D4(code[3]),
        .D5(code[4]), .D6(code[5]), .D7(code[6]), .D8(code[7]),
        .SHIFTIN1(s1), .SHIFTIN2(s2), .SHIFTOUT1(), .SHIFTOUT2(),
        .T1(1'b0), .T2(1'b0), .T3(1'b0), .T4(1'b0), .TBYTEIN(1'b0), .TCE(1'b0),
        .OFB(), .TQ(), .TFB(), .TBYTEOUT());
    OSERDESE2 #(.DATA_RATE_OQ("DDR"), .DATA_RATE_TQ("SDR"), .DATA_WIDTH(10),
                .SERDES_MODE("SLAVE"), .TRISTATE_WIDTH(1)) second (
        .OQ(), .CLK(fast), .CLKDIV(dot), .RST(reset), .OCE(1'b1),
        .D1(1'b0), .D2(1'b0), .D3(code[8]), .D4(code[9]),
        .D5(1'b0), .D6(1'b0), .D7(1'b0), .D8(1'b0),
        .SHIFTIN1(1'b0), .SHIFTIN2(1'b0), .SHIFTOUT1(s1), .SHIFTOUT2(s2),
        .T1(1'b0), .T2(1'b0), .T3(1'b0), .T4(1'b0), .TBYTEIN(1'b0), .TCE(1'b0),
        .OFB(), .TQ(), .TFB(), .TBYTEOUT());
    OBUFDS #(.IOSTANDARD("TMDS_33")) pair (.I(q), .O(p), .OB(n));
endmodule

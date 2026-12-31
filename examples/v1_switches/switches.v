// Each switch controls the light above it.
module switches (
    input  wire [9:0] sw,     // ten wires coming in from SW0 to SW9
    output wire [9:0] led     // ten wires going out to LD0 to LD9
);
    assign led = sw;          // connect them. This is not a step, it is always true
endmodule

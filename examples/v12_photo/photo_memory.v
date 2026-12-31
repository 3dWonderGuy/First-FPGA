// A memory that already holds a photo when the circuit starts: 320 x 240 dots, 12 bits each.
// Four dots share one place, so it is 19,200 places long and 48 bits wide.
module photo_memory (
    input  wire        clk,
    input  wire [16:0] address,          // which dot: 0 to 76,799
    output reg  [11:0] colour            // RRRRGGGGBBBB, one tick later
);
    reg [47:0] data [0:320*240/4-1];
    initial $readmemh("photo.mem", data);    // fill it from a text file

    reg [47:0] four = 0;                 // four dots next to each other
    reg [1:0]  which = 0;                // and which of them we want
    always @(posedge clk) begin
        four  <= data[address[16:2]];    // without the two lowest bits: divided by 4
        which <= address[1:0];           // the two lowest bits: the rest
    end

    always @(*)
        case (which)
            0: colour = four[47:36];
            1: colour = four[35:24];
            2: colour = four[23:12];
            3: colour = four[11:0];
        endcase
endmodule

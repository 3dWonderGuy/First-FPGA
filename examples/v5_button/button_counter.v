// Counts presses of BTN0 twice: with and without waiting for a steady signal.
module button_counter #(
    parameter STEADY = 1_000_000
)(
    input  wire       clk,
    input  wire       btn_count,     // BTN0: count
    input  wire       btn_clear,     // BTN1: back to 0
    output reg  [4:0] quick = 0,     // LD0 to LD4: does not wait
    output reg  [4:0] clean = 0      // LD5 to LD9: waits until it is steady
);
    wire quick_press, clean_press, clear;

    button #(.STEADY(1))      quick_button (.clk(clk), .pin(btn_count), .level(),      .pressed(quick_press));
    button #(.STEADY(STEADY)) clean_button (.clk(clk), .pin(btn_count), .level(),      .pressed(clean_press));
    button #(.STEADY(STEADY)) clear_button (.clk(clk), .pin(btn_clear), .level(clear), .pressed());

    always @(posedge clk) begin
        if (clear) begin
            quick <= 0;
            clean <= 0;
        end else begin
            if (quick_press) quick <= quick + 1;
            if (clean_press) clean <= clean + 1;
        end
    end
endmodule

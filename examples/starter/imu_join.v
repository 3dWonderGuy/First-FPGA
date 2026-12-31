// The motion sensor is two chips in one, each with its own data-out wire.
// The processor has one data-in wire, so pass on the chip that is selected.
module imu_join (
    input  wire ss_ag,           // 0 = accelerometer and gyroscope selected
    input  wire sdo_ag,
    input  wire sdo_m,
    output wire miso
);
    assign miso = ss_ag ? sdo_m : sdo_ag;
endmodule

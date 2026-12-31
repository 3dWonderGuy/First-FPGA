// Goes through whole pictures and compares every dot with the photo file.
`timescale 1ns / 1ps
module photo_test;
    reg clk = 0;
    reg [9:0] x = 790, y = 524;          // just before a new picture
    reg [4:0] sw = 0;
    wire [7:0] red, green, blue;
    reg [47:0] file [0:19199];           // four dots in each line
    reg [11:0] want;
    integer n, row, column, grey, out, checked = 0, wrong = 0;

    photo my_circuit (.clk(clk), .x(x), .y(y), .sw(sw), .red(red), .green(green), .blue(blue));
    always #5 clk = ~clk;
    always @(posedge clk)                // the same way as the screen block
        if (x == 799) begin
            x <= 0;
            y <= (y == 524) ? 0 : y + 1;
        end else
            x <= x + 1;

    initial begin
        $readmemh("photo.mem", file);
        for (n = 0; n < 7; n = n + 1) begin
            case (n)                     // nothing, each filter alone, then all together
                0: begin sw = 5'b00000; out = $fopen("0_photo.ppm", "w");    end
                1: begin sw = 5'b00001; out = $fopen("1_negative.ppm", "w"); end
                2: begin sw = 5'b00010; out = $fopen("2_grey.ppm", "w");     end
                3: begin sw = 5'b00100; out = $fopen("3_mirror.ppm", "w");   end
                4: begin sw = 5'b01000; out = $fopen("4_down.ppm", "w");     end
                5: begin sw = 5'b10000; out = $fopen("5_squares.ppm", "w");  end
                6: begin sw = 5'b11111; out = $fopen("6_all.ppm", "w");      end
            endcase
            $fwrite(out, "P3\n640 480\n255\n");
            @(negedge clk);
            while (!(x == 0 && y == 0)) @(negedge clk);
            while (y < 480) begin
                if (x < 640) begin
                    column = x / 2;
                    row    = y / 2;
                    if (sw[2]) column = 319 - column;
                    if (sw[3]) row    = 239 - row;
                    if (sw[4]) begin column = column - column % 8; row = row - row % 8; end
                    want = file[(320 * row + column) / 4] >> (12 * (3 - column % 4));
                    if (sw[1]) begin
                        grey = (want[11:8] + 2 * want[7:4] + want[3:0]) / 4;
                        want = grey * 12'h111;
                    end
                    if (sw[0]) want = 12'hFFF - want;
                    if (red !== want[11:8] * 17 || green !== want[7:4] * 17 || blue !== want[3:0] * 17) wrong = wrong + 1;
                    checked = checked + 1;
                    $fwrite(out, "%0d %0d %0d\n", red, green, blue);
                end
                @(negedge clk);
            end
            $fclose(out);
        end
        $display("%0d dots checked, %0d wrong", checked, wrong);
        $finish;
    end
endmodule

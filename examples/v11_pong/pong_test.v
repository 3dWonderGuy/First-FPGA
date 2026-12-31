// A robot plays Pong. Then it stops, and the ball must be missed. Two pictures are saved.
`timescale 1ns / 1ps
module pong_test;
    reg clk = 0, move = 0, left = 0, right = 0;
    wire [9:0] ball_x, ball_y, paddle;
    wire missed, point, restart;
    reg  [9:0] x = 0, y = 0;
    wire [7:0] red, green, blue;
    integer picture, points = 0, misses = 0, wrong = 0, file, i, j, balls;

    rules my_rules (.clk(clk), .move(move), .left(left), .right(right), .ball_x(ball_x), .ball_y(ball_y),
                    .paddle(paddle), .missed(missed), .point(point), .restart(restart));
    paint my_paint (.x(x), .y(y), .ball_x(ball_x), .ball_y(ball_y), .paddle(paddle), .missed(missed),
                    .red(red), .green(green), .blue(blue));
    always #5 clk = ~clk;

    task next_picture;
        begin
            repeat (3) @(negedge clk);
            move = 1; #1;
            if (point) points = points + 1;
            if (restart) misses = misses + 1;
            @(negedge clk);
            move = 0;
            // The ball must stay between the walls, and the paddle too
            if (ball_x < 20 || ball_x > 619 || ball_y < 20) wrong = wrong + 1;
            if (paddle < 10 || paddle > 530) wrong = wrong + 1;
        end
    endtask

    // Paints all 307,200 dots into a file that any picture program can open
    task save(input [8*12-1:0] name, input integer expected);
        begin
            file = $fopen(name, "w");
            $fwrite(file, "P3\n640 480\n255\n");
            balls = 0;
            for (j = 0; j < 480; j = j + 1)
                for (i = 0; i < 640; i = i + 1) begin
                    x = i; y = j; #0.001;
                    $fwrite(file, "%0d %0d %0d\n", red, green, blue);
                    if ({red, green, blue} == 24'hFFD000) balls = balls + 1;
                end
            $fclose(file);
            if (balls != expected) wrong = wrong + 1;
        end
    endtask

    initial begin
        for (picture = 0; picture < 5000; picture = picture + 1) begin
            right = (ball_x > paddle + 60);          // the robot follows the ball
            left  = (ball_x < paddle + 40);
            next_picture;
            if (picture == 1234) save("game.ppm", 317);   // dots in a circle of radius 10
        end
        $display("The robot played 5000 pictures: %0d points, %0d misses", points, misses);
        if (misses != 0 || points < 20) wrong = wrong + 1;

        left = 0; right = 1;                         // now it only goes to the right
        while (!missed) next_picture;
        save("missed.ppm", 226);                     // its lower part is below the picture
        repeat (3000) next_picture;
        $display("Without looking at the ball: %0d misses", misses);
        if (misses == 0) wrong = wrong + 1;
        $display("%0d wrong", wrong);
        $finish;
    end
endmodule

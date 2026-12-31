// Decides the colour of the dot at x, y. No clock: only a long chain of questions.
module flappy_paint (
    input  wire [9:0]  x, y,
    input  wire [8:0]  bird_y,           // top of the bird
    input  wire [1:0]  wing,
    input  wire [26:0] pipe0, pipe1, pipe2,
    input  wire [4:0]  scroll,           // moves the ground
    input  wire        night,
    input  wire        letter, shadow,   // is there text at this dot?
    output reg  [7:0]  red, green, blue
);
    localparam BIRD_X = 150, GROUND = 430;

    // The bird. Each of its dots is 2 x 2 dots on the screen
    wire [9:0] bx = x - BIRD_X;
    wire [9:0] by = y - bird_y;
    wire [3:0] bird_dot;
    bird my_bird (.wing(wing), .row(by[4:1]), .column(bx[5:1]), .dot(bird_dot));
    wire on_bird = (bx < 34) && (by < 24) && (bird_dot != 0);

    // Three pipes, three copies of the same circuit
    wire [2:0] on_pipe, edge_;
    wire [6:0] u0, u1, u2;
    pipe p0 (.x(x), .y(y), .place(pipe0), .on(on_pipe[0]), .line(edge_[0]), .across(u0));
    pipe p1 (.x(x), .y(y), .place(pipe1), .on(on_pipe[1]), .line(edge_[1]), .across(u1));
    pipe p2 (.x(x), .y(y), .place(pipe2), .on(on_pipe[2]), .line(edge_[2]), .across(u2));
    wire [6:0] u = on_pipe[0] ? u0 : on_pipe[1] ? u1 : u2;
    wire       pipe_edge = |(on_pipe & edge_);

    // Clouds and bushes: rows of circles. Inside if dx*dx + dy*dy < r*r
    wire signed [7:0]  cx = $signed({2'b0, x[5:0]}) - 32;
    wire signed [7:0]  gx = $signed({3'b0, x[4:0]}) - 16;
    wire signed [10:0] cy = $signed({1'b0, y}) - ((x[6]) ? 385 : 372);
    wire signed [10:0] gy = $signed({1'b0, y}) - ((x[5]) ? 418 : 412);
    wire cloud = (cy >= 0) || (cy > -40 && cx * cx + cy * cy < 1500);
    wire bush  = (gy >= 0) || (gy > -20 && gx * gx + gy * gy < 380);
    wire star  = (x[5:1] == {y[6:4], 2'b01}) && (y[4:1] == {x[7:6], 2'b10}) && (y < 300);

    always @(*) begin
        // From the back to the front: the last one that fits wins
        if (night) {red, green, blue} = {8'd10, 8'd16 + y[8:4], 8'd48 + y[8:3]};
        else       {red, green, blue} = {8'd70 + y[8:2], 8'd185 + y[8:4], 8'd215};
        if (night && star) {red, green, blue} = 24'hFFFFC0;
        if (cloud)         {red, green, blue} = night ? 24'h28405C : 24'hE6F8EC;
        if (bush)          {red, green, blue} = night ? 24'h1C5030 : 24'h7ED87C;
        if (|on_pipe) begin
            if (pipe_edge)                 {red, green, blue} = 24'h28401C;
            else if (u >= 10 && u < 16)    {red, green, blue} = 24'hDCF8A0;     // shining
            else if (u >= 50)              {red, green, blue} = 24'h4C8C24;     // in the shade
            else                           {red, green, blue} = 24'h74BF2E;
        end
        if (y >= GROUND) begin
            if (y < GROUND + 3)            {red, green, blue} = 24'h28401C;
            else if (y < GROUND + 16)
                if ((x[4:0] + scroll + y[4:0]) & 5'd16) {red, green, blue} = 24'h9CE659;
                else                                    {red, green, blue} = 24'h5BA02C;
            else if (y < GROUND + 19)      {red, green, blue} = 24'hB8963C;
            else                           {red, green, blue} = 24'hDED895;
        end
        if (on_bird)
            case (bird_dot)
                1:       {red, green, blue} = 24'h382818;
                2:       {red, green, blue} = 24'hFAD21E;
                3:       {red, green, blue} = 24'hFFFFFF;
                4:       {red, green, blue} = 24'hF09020;
                default: {red, green, blue} = 24'hF04A28;
            endcase
        if (shadow) {red, green, blue} = 24'h202020;
        if (letter) {red, green, blue} = 24'hFFFFFF;
    end
endmodule

// One pair of pipes with a gap. Is this dot on it?
module pipe (
    input  wire [9:0]  x, y,
    input  wire [26:0] place,            // [9:0] left side + 72, [18:10] top of the gap, [26:19] its height
    output wire        on,
    output wire        line,             // the dark line around it
    output wire [6:0]  across            // 0 to 67 from left to right
);
    // We add 72 to both sides, so that a pipe can leave on the left without a negative number
    wire [10:0] w = {1'b0, x} + 72 - place[9:0];
    wire [9:0]  top = place[18:10], bottom = place[18:10] + place[26:19];
    wire inside = (w < 68);
    wire open   = (y >= top) && (y < bottom);
    wire cap    = (y + 24 >= top) && (y < bottom + 24);       // the wide ends of the pipes
    assign across = w[6:0];
    assign on   = inside && !open && (cap || (w >= 4 && w < 64));
    assign line = cap ? (w < 2 || w >= 66 || y + 2 >= top && y < top || y >= bottom && y < bottom + 2
                         || y + 24 < top + 2 || y + 2 >= bottom + 24)
                      : (w < 6 || w >= 62);
endmodule

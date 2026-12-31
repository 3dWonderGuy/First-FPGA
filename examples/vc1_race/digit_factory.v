// Adds up all digits of all numbers from 0 to 65535, with 1 worker or with 16.
module digit_factory (
    input  wire        clk,              // 100 MHz
    input  wire [31:0] control,          // [15:0] one number, [16] use 16 workers,
                                         // [29:28] what to answer, [31] go
    output reg  [31:0] answer = 0        // 0: digits of the one number, 1: the sum, 2: finished
);
    // One single number: for comparing the way to the circuit and back
    wire [19:0] one;
    digits d_one (.number(control[15:0]), .out(one));

    // The boss: hands out the next numbers at every tick
    reg         old_go = 0, busy = 0, many = 0;
    reg  [15:0] next = 0;
    wire        start = control[31] & ~old_go;
    wire        last  = many ? (next == 65520) : (next == 65535);
    always @(posedge clk) begin
        old_go <= control[31];
        if (start) begin
            busy <= 1;
            many <= control[16];
            next <= 0;
        end else if (busy) begin
            next <= next + (many ? 16 : 1);
            if (last) busy <= 0;
        end
    end

    // The workers: 16 copies of the same circuit. Each one has two steps, like in V9
    wire [95:0] sums;                    // 6 bits from each worker
    genvar w;
    generate
        for (w = 0; w < 16; w = w + 1) begin : worker
            wire [15:0] my_number = next + w;
            wire [19:0] d;
            digits my_digits (.number(my_number), .out(d));
            reg [19:0] step1 = 0;
            reg [5:0]  step2 = 0;
            always @(posedge clk) begin
                step1 <= (w == 0 || many) ? d : 0;           // with one worker, the others give 0
                step2 <= step1[3:0] + step1[7:4] + step1[11:8] + step1[15:12] + step1[19:16];
            end
            assign sums[6*w +: 6] = step2;
        end
    endgenerate

    // Put the results of all workers together, and add them to the total
    reg [9:0]  together = 0;
    reg [31:0] total = 0;
    reg [2:0]  valid = 0;                // which steps have real numbers in them
    integer k;
    reg [9:0]  t;
    always @(*) begin
        t = 0;
        for (k = 0; k < 16; k = k + 1) t = t + sums[6*k +: 6];
    end
    always @(posedge clk) begin
        together <= t;
        valid    <= {valid[1:0], busy};
        if (start)         total <= 0;
        else if (valid[2]) total <= total + together;
    end
    reg finished = 0;
    always @(posedge clk)
        if (start)                              finished <= 0;
        else if (!busy && valid == 0 && old_go) finished <= 1;

    always @(posedge clk)
        case (control[29:28])
            0:       answer <= one;
            1:       answer <= total;
            default: answer <= finished;
        endcase
endmodule

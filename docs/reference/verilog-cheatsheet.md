# Verilog cheat sheet

Everything here is used in the [Verilog projects](../verilog/01_switches.md). The values were checked in the simulator.

## A module

```verilog
module my_circuit #(
    parameter TICKS = 100            // a number you can change from outside
)(
    input  wire       clk,
    input  wire [3:0] a,             // four wires, a[3] to a[0]
    output wire       light,
    output reg  [7:0] number = 0
);
    // your circuit
endmodule
```

Use it inside another one: `my_circuit #(.TICKS(50)) name (.clk(clk), .a(sw), .light(led), .number());`
Empty brackets mean: not connected.

## Wire or reg?

| You write | It is | Set it with |
|---|---|---|
| `wire` | A connection. It follows at once | `assign`, or the output of a module |
| `reg` in `always @(posedge clk)` | **Flip-flops**: it remembers | `<=` |
| `reg` in `always @(*)` | Only wires, in spite of the name | `=` |

## The three ways to describe a circuit

```verilog
assign sum = a + b;                  // always, at once

always @(posedge clk)                // at each tick: this one remembers
    if (clear) count <= 0;
    else       count <= count + 1;

always @(*)                          // a choice, without remembering
    case (state)
        0:       colour = 3'b100;
        1:       colour = 3'b010;
        default: colour = 3'b000;    // do not forget this one
    endcase
```

## Numbers

| You write | It means |
|---|---|
| `8'd200` | 8 bits, decimal 200 |
| `8'hC8` | 8 bits, hexadecimal, also 200 |
| `8'b1100_1000` | 8 bits, binary, also 200. The `_` is only for reading |
| `4'd20` | Too large for 4 bits: becomes 4 |

## Calculating and comparing

Examples with `a = 4'b1100` (12) and `b = 4'b1010` (10):

| Code | Result | Name |
|---|---|---|
| `a & b` | `1000` | AND, bit by bit |
| `a | b` | `1110` | OR |
| `a ^ b` | `0110` | XOR: different? |
| `~a` | `0011` | NOT |
| `&a` | `0` | Are **all** bits 1? |
| `|a` | `1` | Is **any** bit 1? |
| `a && b` | `1` | Both are not zero |
| `a >> 2` | `0011` | Move right: divided by 4 |
| `a[3:2]` | `11` | Take out some bits |
| `{a, b}` | `11001010` | Put side by side |
| `{3{2'b10}}` | `101010` | Repeat |
| `(a > b) ? a : b` | `1100` | Choose: the larger one |

## Below zero

```verilog
wire signed [7:0] t = -8'sd5;
wire signed [7:0] half = t >>> 1;    // >>> keeps the sign: -3
```

One part without `signed` makes the **whole** calculation unsigned. That is the most common mistake with it.

## Many copies

```verilog
genvar i;
generate
    for (i = 0; i < 4; i = i + 1) begin : adder
        full_adder fa (.a(a[i]), .b(b[i]), .carry_in(c[i]), .sum(s[i]), .carry_out(c[i+1]));
    end
endgenerate
```

A `for` builds hardware. It does not run.

## Memory

```verilog
reg [7:0] data [0:1023];                     // 1024 places with 8 bits
initial $readmemh("start.mem", data);        // fill it from a file
always @(posedge clk) out <= data[address];  // the answer comes one tick later
```

## Only for tests

| Code | Does |
|---|---|
| `` `timescale 1ns / 1ps `` | `#1` means one nanosecond |
| `always #5 clk = ~clk;` | Makes a clock of 100 MHz |
| `#20;` | Waits 20 nanoseconds |
| `@(posedge clk);` | Waits for the next tick |
| `$display("%0d %b %h", n, n, n);` | Prints decimal, binary, hexadecimal |
| `if (out !== want)` | Compare with `!==`, so that `x` counts as wrong |
| `$finish;` | Ends the test |

## Pins: one line in `pins.xdc`

```tcl
set_property -dict {PACKAGE_PIN H16 IOSTANDARD LVCMOS33} [get_ports {clk}]
create_clock -period 10.000 -name clk [get_ports clk]
```

[Find a pin](pins.md) has the names for all parts.

## Rules that save hours

| Rule | Why | More |
|---|---|---|
| In `always @(posedge clk)` always use `<=` | All flip-flops change at the same moment | [V4](../verilog/04_blink.md) |
| Everything from outside goes through two flip-flops | A button does not know our clock | [V5](../verilog/05_button.md) |
| Set a `reg` in only **one** `always` block | Two would fight for it | |
| Look at **WNS** after each build | Below 0, the circuit may fail | [V4](../verilog/04_blink.md) |
| Too slow? Put flip-flops in between | Two short steps are better than a long one | [V9](../verilog/09_fade.md) |
| One circuit, one clock | Signals between clocks arrive at bad moments | [V11](../verilog/11_pong.md) |

## Read more (official)

- RealDigital: [A brief introduction to Verilog](https://www.realdigital.org/downloads/bb287ca0b3a8e31f5d5c9709af937856.pdf) (PDF)
- AMD: [All that Vivado understands](https://docs.amd.com/r/en-US/ug901-vivado-synthesis)

`timescale 1ns/1ps
// whole circuit with a stand-in for the screen (fast clock), saves one picture per scene
module screen(input clk, output dot, output reg [9:0] x=0, output reg [9:0] y=520, output new_picture,
 input [7:0] red,green,blue, output hdmi_clk_p,hdmi_clk_n, output [2:0] hdmi_d_p,hdmi_d_n);
 reg [1:0] q=0; always @(posedge clk) q<=q+1; assign dot=q[1];
 always @(posedge dot) if(x==799) begin x<=0; y<=(y==524)?0:y+1; end else x<=x+1;
 assign new_picture=(x==0)&&(y==480);
endmodule
module shot; reg clk=0; always #5 clk=~clk; reg [31:0] order=0; wire [31:0] answer;
 flappy_picture d(.clk(clk),.order(order),.answer(answer),.hdmi_clk_p(),.hdmi_clk_n(),.hdmi_d_p(),.hdmi_d_n());
 integer f,n,i; reg [31:0] orders[0:255]; reg [255:0] name;
 initial begin
  if(!$value$plusargs("IN=%s",name)) $finish; $readmemh(name,orders); 
  for(i=0;i<256;i=i+1) if(orders[i]!==32'hx) begin @(negedge clk) order=orders[i]; repeat(3) @(negedge clk); end
  if(!$value$plusargs("OUT=%s",name)) $finish; f=$fopen(name,"w"); $fwrite(f,"P3 640 480 255\n");
  wait(d.y==0);
  while(d.y<480) begin @(negedge d.dot); if(d.x<640 && d.y<480) $fwrite(f,"%0d %0d %0d\n",d.red,d.green,d.blue); end
  $fclose(f); $display("answer %h",answer); $finish; end
endmodule

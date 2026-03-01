`timescale 10ns/1ns
module top_module_tb;
reg a;
reg b;
wire q;
top_module UUT(a, b, q);

initial begin
    a = 0;
    b = 0;
    #200 $stop;
end

always #40 a = ~a;
always #20 b = ~b;


endmodule
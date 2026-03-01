`timescale 1ns/1ps
module dff1_tb;
reg clk_test;
reg data_test;
reg reset_test;
wire q_test;

initial begin
    clk_test = 0;
    data_test = 0;
    reset_test = 1;
    #600
    reset_test = 0;
    #1500
    reset_test = 1;
end

always #40 clk_test = ~clk_test;
always #100 data_test = ~data_test;


dff1 UUT(.Q(q_test), .Clock(clk_test), .Data(data_test), .Reset(reset_test));

endmodule
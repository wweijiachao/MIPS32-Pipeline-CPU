module s_cycle_cpu_tb;
reg clk;
reg reset;

s_cycle_cpu UUT(.clock(clk), .reset(reset));

initial begin
    clk = 0;
    reset = 1;
    #5 reset = 0;
    #5 reset = 1;
    UUT.IM.ins_memory = 32768'b0;
end
always #5 clk = ~clk;

initial $readmemh("C:/Users/weiji/Desktop/inst", UUT.IM.ins_memory);

endmodule
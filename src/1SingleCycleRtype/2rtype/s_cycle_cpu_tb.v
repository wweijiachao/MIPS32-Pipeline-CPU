module s_cycle_cpu_tb;
reg clk;
reg reset;

s_cycle_cpu UUT(.clock(clk), .reset(reset));
reg [32:0] i;

initial $readmemh("C:/Users/weiji/Desktop/inst", UUT.IM.ins_memory);
initial $readmemh("C:/Users/weiji/Desktop/data", UUT.GPR.gp_registers);
initial begin
    clk = 0;
    reset = 1;
    #5 reset = 0;
    #5 reset = 1;
end
always #5 clk = ~clk;


endmodule
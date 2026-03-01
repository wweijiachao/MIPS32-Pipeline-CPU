module s_cycle_cpu_tb;
reg clk;
reg reset;

s_cycle_cpu UUT(.clock(clk), .reset(reset));
reg [32:0] i;

initial $readmemh("C:/Users/weiji/Desktop/inst", UUT.IM.ins_memory);
initial $readmemh("C:/Users/weiji/Desktop/data", UUT.GPR.gp_registers);
initial $readmemh("C:/Users/weiji/Desktop/dmem", UUT.DM.data_memory);
initial begin
    clk = 0;
    reset = 1;
    #5 reset = 0;
    #5 reset = 1;


end
// initial begin
//     forever begin
//         if (UUT.instr == 32'h08000c15) $finish;
//     end
// end
always #5 clk = ~clk;
initial $monitor("pc= %8h, inst= %8h", UUT.pc, UUT.instr);

endmodule
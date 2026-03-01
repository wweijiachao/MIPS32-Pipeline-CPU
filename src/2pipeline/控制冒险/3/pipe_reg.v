module pipe_reg #(parameter width = 64)(
    output [width - 1 : 0]  pr_out,
    input                   clock,
    input                   reset,
    input                   write,  // 写信号
    input                   flush,  // 清零信号
    input  [width - 1 : 0]  pr_in
);

reg [width - 1 : 0] pr;
reg [31:0] npc;
always @(posedge clock) begin
    if(!reset) pr <= 0;
    else if(write) begin
        npc <= pr[63:32];
        if(flush) begin
            pr <= 0;
            pr[63:32] <= npc;
        end
        else pr <= pr_in;
    end
end

assign pr_out = pr;

endmodule
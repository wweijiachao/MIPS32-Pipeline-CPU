module pc(pc, clock, reset, npc, write);
output [31:0] pc;
input clock;
input reset;
input write;
input [31:0] npc;

reg [31:0] rpc;
always @(posedge clock) begin
    if(!reset) begin
        rpc <= 32'h0000_3000;
    end else if(write)begin
        rpc <= npc;
    end else rpc <= rpc;
end
assign pc = rpc;

endmodule

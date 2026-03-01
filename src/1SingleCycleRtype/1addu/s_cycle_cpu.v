module s_cycle_cpu(clock, reset);
input clock;
input reset;

wire [31:0] pc;
wire [31:0] npc;
wire [31:0] instr;
wire [31:0] data;
wire [31:0] aa;
wire [31:0] bb;

alu ALU(.a(aa),
        .b(bb),
        .c(data)
);
gpr GPR(.rt(instr[20:16]),
        .rs(instr[25:21]),
        .clock(clock),
        .num_write(instr[15:11]),
        .data_write(data),
        .reg_write(1'b1),
        .a(aa),
        .b(bb)
);
im IM(  .instruction(instr),
        .pc(pc)
);
pc PC(  .pc(pc),
        .clock(clock),
        .reset(reset),
        .npc(npc)
);

/*
always@(posedge clock) begin
    if(!reset) begin
        npc <= 32'h0000_3004;
    end
    else npc <= pc + 32'h4;
end
*/
assign npc = pc + 4;

endmodule
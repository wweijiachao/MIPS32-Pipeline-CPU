module s_cycle_cpu(clock, reset);
input clock;
input reset;

wire [31:0] pc;
wire [31:0] npc;
wire [31:0] instr;
wire [31:0] data;
wire [31:0] aa;
wire [31:0] bb;
wire reg_write;
wire [3:0] aluop;

alu ALU(.a(aa),
        .b(bb),
        .c(data),
        .alu_op(aluop)
);
gpr GPR(.rt(instr[20:16]),
        .rs(instr[25:21]),
        .clock(clock),
        .num_write(instr[15:11]),
        .data_write(data),
        .reg_write(reg_write),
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
ctrl CTRL(  .reg_write(reg_write),
            .aluop(aluop),
            .op(instr[31:26]),
            .funct(instr[5:0])
);

assign npc = pc + 4;

endmodule
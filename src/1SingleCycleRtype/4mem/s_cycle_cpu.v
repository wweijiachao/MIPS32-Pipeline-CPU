module s_cycle_cpu(clock, reset);
input clock;
input reset;

wire [31:0] pc;
wire [31:0] npc;
wire [31:0] instr;
wire [31:0] data;       // 要写入寄存器的数据
wire [31:0] aa;         // alu的输入a
wire [31:0] bb;         // alu的输入b
wire [31:0] alu_out;    // alu的输出
wire reg_write;
wire sel_alu, sel_reg, sel_ext, mem_write, sel_data_write;
wire [3:0] aluop;       // alu的控制信号
wire [4:0] reg_num_write;   // 写寄存器的编号
wire [31:0] reg_out1;   // 寄存器的两个输出数据
wire [31:0] reg_out2;
wire [31:0] imm_ext;    // 扩展后的立即数

wire [4:0] rs, rt, rd;
wire [5:0] op, funct;
wire [15:0] imm;

wire [31:0] dm_out;

assign op = instr[31:26];
assign rs = instr[25:21];
assign rt = instr[20:16];
assign rd = instr[15:11];
assign funct = instr[5:0];
assign imm = instr[15:0];

mux #(5) MUX_REG (   .in_0(rt),
                .in_1(rd),
                .out(reg_num_write),
                .sel(sel_reg)
);
mux MUX_ALU (   .in_0(reg_out2),
                .in_1(imm_ext),
                .out(bb),
                .sel(sel_alu)
);
extend EXT  (   .in(imm),
                .out(imm_ext),
                .s_extend(sel_ext)
);

alu ALU(.a(reg_out1),
        .b(bb),
        .c(alu_out),
        .alu_op(aluop)
);
gpr GPR(.rt(rt),
        .rs(rs),
        .clock(clock),
        .num_write(reg_num_write),
        .data_write(data),
        .reg_write(reg_write),
        .a(reg_out1),
        .b(reg_out2)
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
            .funct(instr[5:0]),
            .sel_alu(sel_alu),
            .sel_reg(sel_reg),
            .sel_ext(sel_ext),
            .sel_data_write(sel_data_write),
            .mem_write(mem_write)
);

mux MUX_DATA(
    .in_0(alu_out),
    .in_1(dm_out),
    .out(data),
    .sel(sel_data_write)
);
dm DM (
    .address(alu_out),
    .data_in(reg_out2),
    .clock(clock),
    .mem_write(mem_write),
    .data_out(dm_out)
);

assign npc = pc + 4;

endmodule
`include "header.v"
module pipeline_cpu(
    input clock,
    input reset
);

// initial begin
//     // $system("cat pipeline_cpu_test.v"); // 对于Linux或MacOS
//     $system("echo ========================================"); // 对于Linux或MacOS
//     // $system("cat fibonacci3.txt"); // 对于Linux或MacOS
//     $system("cat halt2.txt"); // 对于Linux或MacOS

//     // $system("ls -a"); // 对于Linux或MacOS
// end


wire pc_ppl_write, id_exe_flush;    // 阻塞控制信号
wire if_id_flush;                   // if_id的flush信号，用于跳转的阻塞

// 流水线寄存器的输入输出口
wire [63:0] if_id_in, if_id_out;
wire [152:0] id_ex_in, id_ex_out;   // 133 + 9控制
wire [114:0] ex_me_in, ex_me_out;   // 101 + 4
wire [103:0] me_wb_in, me_wb_out;    // 101 + 3 

// ********************* 第1级 if
wire [31:0] pc, npc;
// 几个npc的可能值，npc选择器的输入
// beq, jr, j/jal, pc+4
wire [31:0] beq_addr, reg_addr, abs_addr, pc4;
assign pc4 = pc + 4;

wire [1:0] s_npc;           // npc选择器的选择信号
mux4 #(32) MUX_NPC (
    .in_0(beq_addr),
    .in_1(reg_addr),
    .in_2(abs_addr),
    .in_3(pc4),
    .out(npc),
    .sel(s_npc)
);

wire [31:0] instr_if;    // 指令
im IM (
    .pc(pc),
    .instruction(instr_if)
);
pc PC(
    .pc(pc),
    .npc(npc),
    .clock(clock),
    .reset(reset),
    .write(pc_ppl_write)
);
// assign if_id_in[63:32] = npc;
// assign if_id_in[31:0] = instr_if;
assign if_id_in = {npc, instr_if};
pipe_reg #(64) IF_ID(
    .pr_out(if_id_out),
    .pr_in(if_id_in),
    // .write(1'b1),
    .write(pc_ppl_write),
    .flush(if_id_flush),
    .clock(clock),
    .reset(reset)
);

// **************** 第2级 id
wire [31:0] instr_id;
wire [31:0] pc_id;
wire [4:0] rs, rt, rd, shamt;
wire [15:0] imm_id;
wire [5:0] op, funct;
wire [31:0] imm32_id;
wire [4:0] reg_num_write_id;
wire [25:0] instr_index_id;

assign pc_id = if_id_out[63:32];
assign instr_id = if_id_out[31:0];

assign op = instr_id[31:26];
assign rs = instr_id[25:21];
assign rt = instr_id[20:16];
assign rd = instr_id[15:11];
assign shamt = instr_id[10:6];
assign funct = instr_id[5:0];
assign imm_id = instr_id[15:0];
assign instr_index_id = instr_id[25:0];

// wire ifidNULL;
// assign ifidNULL = (if_id_out == 64'b0) ? 1'b1 : 1'b0;

// 控制信号
wire reg_write, s_ext;
wire[1:0] s_num_write;

wire [31:0] gpr_out1, gpr_out2; // gpr读出的两个数据
wire [4:0] reg_num;             // 要写的寄存器号，第5级产生
wire [31:0] reg_data;           // 要写入寄存器的数据，5级产生

wire s_b_id, mem_write_id, reg_write_id;
wire [1:0] s_data_write_id;
wire [3:0] aluop_id;

// ID旁路控制模块
wire [1:0] s_forwardA2, s_forwardB2;
ctrl_fwd_id CTRL_FWD_ID(
    .forwardA2(s_forwardA2),
    .forwardB2(s_forwardB2),
    .ME_WB_RegWrite(me_wb_out[103]),
    .ME_WB_RegRd(me_wb_out[100:96]),
    .EX_ME_RegWrite(ex_me_out[104]),
    .EX_ME_RegRd(ex_me_out[100:96]),
    .IF_ID_Rs(if_id_out[25:21]),
    .IF_ID_Rt(if_id_out[20:16])
);

wire [31:0] gpr_out1final, gpr_out1final0, gpr_out2final;
mux4 #(32) MUX_FORWARD_ID1(
    .in_0(ex_me_out[63:32]),
    .in_1(reg_data),
    .in_2(gpr_out1),
    .in_3(32'b0),
    .out(gpr_out1final0),
    .sel(s_forwardA2)
);
mux4 #(32) MUX_FORWARD_ID2(
    .in_0(ex_me_out[63:32]),
    .in_1(reg_data),
    .in_2(gpr_out2),
    .in_3(32'b0),
    .out(gpr_out2final),
    .sel(s_forwardB2)
);

mux #(32) MUX_SHAMT(
    .in_0(gpr_out1final0),
    .in_1({27'b0, shamt}),
    .out(gpr_out1final),
    .sel(s_sll)
);

// 用于跳转的地址
assign abs_addr = {pc_id[31:28], instr_index_id, 2'b00};
assign reg_addr = gpr_out1final;

// 阻塞控制模块
wire LOAD, Itp, BEQ;
assign LOAD = id_ex_out[152];
assign Itp = (op == `OP_ADDI || op == `OP_ADDIU || op == `OP_ANDI || op == `OP_ORI || op == `OP_LUI) ? 1'b1 : 1'b0;
assign BEQ = (op == `OP_BEQ) ? 1'b1 : 1'b0;
ctrl_halt CTRL_HALT(
    .pc_ppl_write(pc_ppl_write),
    .id_exe_flush(id_exe_flush),
    .LOAD(LOAD),
    .ITP(Itp),
    .BEQ(BEQ),
    .ID_EX_Rd(id_ex_out[132:128]),
    .ID_EX_Rt(id_ex_out[146:142]),
    .IF_ID_Rs(if_id_out[25:21]),
    .IF_ID_Rt(if_id_out[20:16])
);

wire zero;
assign zero = ((gpr_out1final ^ gpr_out2final) == 0) ? 1'b1 : 1'b0;

assign beq_addr = (imm32_id << 2) + pc_id;

ctrl CTRL (
    // .ifidNULL(ifidNULL),
    .zero(zero),
    .op(op),
    .funct(funct),
    .sel_alu(s_b_id),
    .sel_reg(s_num_write),
    .reg_write(reg_write_id),
    .sel_ext(s_ext),
    .mem_write(mem_write_id),
    .sel_data_write(s_data_write_id),
    .sel_npc(s_npc),
    .sel_sll(s_sll),
    .aluop(aluop_id)
);
gpr GPR(
    .a(gpr_out1),
    .b(gpr_out2),
    .clock(clock),
    .reg_write(reg_write),
    .rs(rs),
    .rt(rt),
    .num_write(reg_num),
    .data_write(reg_data)
);
extend EXT(
    .s_extend(s_ext),
    .in(imm_id),
    .out(imm32_id)
);
mux4 #(5) MUX_ID(
    .in_0(rt),
    .in_1(rd),
    .in_2(5'b11111),
    .in_3(5'b0),
    .out(reg_num_write_id),
    .sel(s_num_write)
);

// 判断是否跳转的控制模块
ctrl_j CTRL_J(
    .if_id_flush(if_id_flush),
    .zero(zero),
    .op(op),
    .funct(funct)
);

assign id_ex_in[132:0] = {reg_num_write_id, pc_id, gpr_out1final, gpr_out2final,imm32_id};
// ctrl
assign id_ex_in[141:133] = {reg_write_id, s_b_id, aluop_id, mem_write_id, s_data_write_id};
// 为了判断旁路，添加rs, rt
assign id_ex_in[151:142] = {rs, rt};
assign id_ex_in[152] = (op == `OP_LW) ? 1'b1 : 1'b0;

pipe_reg #(153) ID_EX (
    .pr_out(id_ex_out),
    .clock(clock),
    .reset(reset),
    .write(1'b1),
    // .flush(1'b0),
    .flush(id_exe_flush),
    .pr_in(id_ex_in)
);



//***********第3级 ex
wire [31:0] pc_ex;
wire [31:0] alu_in1, alu_in2, alu_out, imm32_ex, reg_out2_ex, reg_out1_ex;
wire [4:0] reg_num_write_ex;

assign reg_num_write_ex = id_ex_out[132:128];
assign pc_ex = id_ex_out[127:96];
assign reg_out1_ex = id_ex_out[95:64];
assign reg_out2_ex = id_ex_out[63:32];
assign imm32_ex = id_ex_out[31:0];

wire s_b;
wire [3:0] aluop;
assign s_b = id_ex_out[140];
assign aluop = id_ex_out[139:136];

// 添加两个旁路选择器
wire[1:0] s_forwardA3, s_forwardB3;
ctrl_fwd CTRL_FWD_EX(
    .forwardA3(s_forwardA3),
    .forwardB3(s_forwardB3),
    .EX_ME_RegWrite(ex_me_out[104]),
    .ME_WB_RegWrite(me_wb_out[103]),
    .EX_ME_RegRd(ex_me_out[100:96]),
    .ME_WB_RegRd(me_wb_out[100:96]),
    .ID_EX_Rs(id_ex_out[151:147]),
    .ID_EX_Rt(id_ex_out[146:142])
);

mux4 #(32) MUX_FORWARD_EX1(
    .in_0(ex_me_out[63:32]),
    .in_1(reg_data),
    .in_2(reg_out1_ex),
    .in_3(32'b0),
    .out(alu_in1),
    .sel(s_forwardA3)
);
wire [31:0] forward_ex2_out;
mux4 #(32) MUX_FORWARD_EX2(
    .in_0(ex_me_out[63:32]),
    .in_1(reg_data),
    .in_2(reg_out2_ex),
    .in_3(32'b0),
    .out(forward_ex2_out),
    .sel(s_forwardB3)
);


mux MUX_EX (
    .in_0(forward_ex2_out),
    .in_1(imm32_ex),
    .out(alu_in2),
    .sel(s_b)
);
alu ALU (
    .c(alu_out),
    .a(alu_in1),
    .b(alu_in2),
    .alu_op(aluop)
);

assign ex_me_in[100:0] = {reg_num_write_ex, pc_ex, alu_out, forward_ex2_out};
assign ex_me_in[104:101] = {id_ex_out[141], id_ex_out[135], id_ex_out[134:133]};
// 为了判断阻塞，添加rs, rt
assign ex_me_in[114:105] = id_ex_out[151:142];
pipe_reg #(115) EX_ME(
    .pr_out(ex_me_out),
    .clock(clock),
    .reset(reset),
    .write(1'b1),
    .flush(1'b0),
    .pr_in(ex_me_in)
);

// ***************第4级 me
wire [31:0] pc_me, address, dm_in;
wire [4:0] reg_num_write_me;

assign reg_num_write_me = ex_me_out[100:96];
assign pc_me = ex_me_out[95:64];
assign address = ex_me_out[63:32];
assign dm_in = ex_me_out[31:0];

wire [31:0] dm_out;
wire mem_write;
assign mem_write = ex_me_out[103];

dm DM(
    .data_out(dm_out),
    .clock(clock),
    .address(address),
    .data_in(dm_in),
    .mem_write(mem_write)
);

assign me_wb_in[100:0] = {reg_num_write_me, pc_me, address, dm_out};
assign me_wb_in[103:101] = {ex_me_out[104], ex_me_out[102:101]};
pipe_reg #(104) ME_WB(
    .pr_out(me_wb_out),
    .pr_in(me_wb_in),
    .clock(clock),
    .write(1'b1),
    .flush(1'b0),
    .reset(reset)
);

// 第5级
assign reg_num = me_wb_out[100:96];
wire [1:0] s_data_write;
assign s_data_write = me_wb_out[102:101];
assign reg_write = me_wb_out[103];
mux4 #(32) MUX_WB(
    .sel(s_data_write),
    .in_0(me_wb_out[95:64]),
    .in_1(me_wb_out[63:32]),
    .in_2(me_wb_out[31:0]),
    .in_3(0),
    .out(reg_data)
);

endmodule
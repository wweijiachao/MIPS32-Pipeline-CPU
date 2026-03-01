`include "header.v"




module ctrl(
    // input           ifidNULL,
    output          sel_alu,    // ALU 前面的选择器的选择信号
    output  [1:0]   sel_reg,    // 寄存器堆的写寄存器端口的选择信号
    output          reg_write,  // 写寄存器
    output          sel_ext,    // 符号扩展控制信号
    output          mem_write,  // dm写信号
    output [1:0]    sel_data_write, // dm后面的数据选择器的选择信号
    output [1:0]    sel_npc,
    output          sel_sll,
    output [3:0]    aluop,      // ALU 功能控制信号
    input           zero,
    input  [5:0]    op,         // 指令op段
    input  [5:0]    funct       // 指令funct段
);



reg t_sel_alu, t_sel__reg, t_reg_write;
reg [3:0] t_aluop;

always @(*) begin
    case(op)
        `OP_RTYPE:begin
            case(funct)
                `FUNCT_ADDU, `FUNCT_ADD: t_aluop = `ADD;
                `FUNCT_SUBU:t_aluop = `SUBU;
                `FUNCT_AND: t_aluop = `AND;
                `FUNCT_OR:  t_aluop = `OR;
                `FUNCT_SLT: t_aluop = `SLT;
                `FUNCT_SLL:  t_aluop = `SLL;
            endcase
        end
        `OP_ADDI,`OP_ADDIU: t_aluop = `ADD;
        `OP_ANDI:   t_aluop = `AND;
        `OP_ORI:    t_aluop = `OR;
        `OP_LUI:    t_aluop = `LUI;
        `OP_LW:     t_aluop = `ADD;
        `OP_SW:     t_aluop = `ADD;
    endcase
end

assign sel_alu = (op == `OP_RTYPE) ? 1'b0 : 1'b1;    // Rtype指令，则为第二个寄存器，Itype/lw/sw为立即数
// assign sel_reg = (op == `OP_RTYPE) ? 1'b1 : 1'b0;    // Rtype指令用rd，Itype/lw/sw指令用rs
assign sel_reg = (op == `OP_JAL) ? 2'b10 : (op == `OP_RTYPE) ? 2'b01 : 2'b00;
assign reg_write = (op == `OP_BEQ || op == `OP_SW || op == `OP_J || (op == `OP_RTYPE && funct == `FUNCT_JR)) ? 1'b0 : 1'b1;
assign sel_ext = (op == `OP_ADDI || op == `OP_ADDIU || op == `OP_LW || op == `OP_SW || op == `OP_BEQ) ? 1'b1 : 1'b0;
// assign sel_data_write = (op == `OP_LW || op == `OP_SW) ? 1'b1 : 1'b0;     // 如果是读写存储器指令，为1，否则为0
assign sel_data_write = (op == `OP_JAL) ? 2'b00 : (op == `OP_LW) ? 2'b10 : 2'b01;
assign mem_write = (op == `OP_SW) ? 1'b1 : 1'b0;
assign sel_npc = (op == `OP_J || op == `OP_JAL) ? 2'b10 : (op == `OP_RTYPE && funct == `FUNCT_JR) ? 2'b01 : 
                    (op == `OP_BEQ && zero) ? 2'b00 : 2'b11;
assign sel_sll = (op == `OP_RTYPE && funct == `FUNCT_SLL) ? 1'b1 : 1'b0;

assign aluop = t_aluop;

endmodule
`include "header.v"
module ctrl_j(
    output if_id_flush,
    input zero,
    input [5:0] op,
    input [5:0] funct
);
// 如果跳转，则刷新IF_ID流水线寄存器
assign if_id_flush = ((op == `OP_BEQ && zero) || op == `OP_J || op == `OP_JAL || (op == `OP_RTYPE && funct == `FUNCT_JR)) ? 1'b1 : 1'b0;
endmodule
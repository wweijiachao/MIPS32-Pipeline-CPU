`define ADDU 4'b0001
`define SUBU 4'b0011
`define ADD 4'b0000
`define AND 4'b0100
`define OR 4'b0101
`define SLT 4'b1010

module ctrl(reg_write, aluop, op, funct);
output reg_write;
output [3:0] aluop;
input [5:0] op;
input [5:0] funct;

assign reg_write = 1'b1;
assign aluop = (op == 6'b0) ? funct[3:0] : 4'bx;


endmodule
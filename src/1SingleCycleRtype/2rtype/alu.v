`define ADDU 4'b0001
`define SUBU 4'b0011
`define ADD 4'b0000
`define AND 4'b0100
`define OR 4'b0101
`define SLT 4'b1010

module alu(c, a, b, alu_op);
output [31:0] c;
input [31:0] a;
input [31:0] b;
input [3:0] alu_op;

reg [31:0] cc;

always @(*) begin
    case(alu_op)
        `ADDU, `ADD: cc = a + b;
        `SUBU: cc = a - b;
        `AND: cc = a & b;
        `OR: cc = a | b;
        `SLT: begin
            cc = a - b;
            if(cc[31] == 1'b1) cc = 32'b1;
            else cc = 32'b0;
        end
    endcase
end

assign c = cc;
/*
assign c =  (alu_op == `ADDU) ? (a + b) :
            (alu_op == `SUBU) ? (a - b) :
            (alu_op == `ADD)  ? (a + b) :
            (alu_op == `AND)  ? (a & b) :
            (alu_op == `OR)   ? (a | b) :
            (alu_op == `SLT)  ? ((a < b) ? 32'b1 : 32'b0) :
            32'bx*/






endmodule
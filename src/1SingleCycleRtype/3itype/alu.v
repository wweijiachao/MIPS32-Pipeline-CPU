// `define ADDU 4'b0001
// `define SUBU 4'b0011
// `define ADD 4'b0000
// `define AND 4'b0100
// `define OR 4'b0101
// `define SLT 4'b1010

// `define ADDI 4'b0000
// `define ADDIU 4'b0000
// `define ANDI 4'b0000
// `define ORI 4'b0000
// `define LUI 4'b0000
`include "header.v"

module alu(c, a, b, alu_op);
output [31:0] c;
input [31:0] a;
input [31:0] b;
input [3:0] alu_op;

reg [31:0] cc;

always @(*) begin
    case(alu_op)
        `ADD:   cc = a + b;
        `SUBU:  cc = a - b;
        `AND:   cc = a & b;
        `OR:    cc = a | b;
        `LUI:   cc = {b, 16'b0};
        `SLT:   begin
                    cc = a - b;
                    if(cc[31] == 1'b1) cc = 32'b1;
                    else cc = 32'b0;
                end
        default:cc = 31'h12345678;
    endcase
end
assign c = cc;

endmodule
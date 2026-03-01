module ctrl_fwd(
    output [1:0] forwardA3,
    output [1:0] forwardB3,
    input EX_ME_RegWrite,
    input [4:0] EX_ME_RegRd,
    input [4:0] ID_EX_Rs,
    input [4:0] ID_EX_Rt
);
/*
if(EX_ME.RegWrite 
and (EX_ME.RegRd != 0
and EX_ME.RegRd == ID_EX.RegRs)) ForwardA = 10

if(EX_ME.RegWrite 
and (EX_ME.RegRd != 0
and EX_ME.RegRd == ID_EX.RegRt)) ForwardB = 10

EX_ME.RegWrite
EX_ME.RegRd
ID_EX.Rs Rt 
*/
reg [1:0] A3, B3;
always @(*) begin
    if(EX_ME_RegWrite && EX_ME_RegRd != 0 && EX_ME_RegRd == ID_EX_Rs) begin
        A3 = 2'b0;
    end else A3 = 2'b10;
    if(EX_ME_RegWrite && EX_ME_RegRd != 0 && EX_ME_RegRd == ID_EX_Rt) begin
        B3 = 2'b0;
    end else B3 = 2'b10;
end
assign forwardA3 = A3;
assign forwardB3 = B3;

endmodule
module ctrl_fwd(
    output [1:0] forwardA3,
    output [1:0] forwardB3,
    input EX_ME_RegWrite,
    input ME_WB_RegWrite,
    input [4:0] EX_ME_RegRd,
    input [4:0] ME_WB_RegRd,
    input [4:0] ID_EX_Rs,
    input [4:0] ID_EX_Rt
);
/* EX 冒险
if(EX_ME.RegWrite 
and (EX_ME.RegRd != 0)
and (EX_ME.RegRd == ID_EX.RegRs)) ForwardA = 10

if(EX_ME.RegWrite 
and (EX_ME.RegRd != 0)
and (EX_ME.RegRd == ID_EX.RegRt)) ForwardB = 10

EX_ME.RegWrite
EX_ME.RegRd
ID_EX.Rs Rt 
*/
/*MEM冒险
if(ME_WB.RegWrite
and (ME_WB.RegRd != 0)
and (ME_WB.RegRd == ID_EX.RegRs)) ForwardA = 01

if(ME_WB.RegWrite
and (ME_WB.RegRd != 0)
and (ME_WB.RegRd == ID_EX.RegRt)) ForwardB = 01
*/
reg [1:0] A3, B3;
always @(*) begin
    if(EX_ME_RegWrite && EX_ME_RegRd != 0 && EX_ME_RegRd == ID_EX_Rs) begin
        A3 = 2'b0;
    end else if(ME_WB_RegWrite && ME_WB_RegRd != 0 && ME_WB_RegRd == ID_EX_Rs)begin
        A3 = 2'b01;
    end else A3 = 2'b10;
    if(EX_ME_RegWrite && EX_ME_RegRd != 0 && EX_ME_RegRd == ID_EX_Rt) begin
        B3 = 2'b0;
    end else if(ME_WB_RegWrite && ME_WB_RegRd != 0 && ME_WB_RegRd == ID_EX_Rt) begin
        B3 = 2'b01;
    end else B3 = 2'b10;
end
assign forwardA3 = A3;
assign forwardB3 = B3;

endmodule
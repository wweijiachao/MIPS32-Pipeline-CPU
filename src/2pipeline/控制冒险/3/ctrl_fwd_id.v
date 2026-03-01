module ctrl_fwd_id(
    output [1:0] forwardA2,
    output [1:0] forwardB2,
    input ME_WB_RegWrite,
    input [4:0] ME_WB_RegRd,
    input EX_ME_RegWrite,
    input [4:0] EX_ME_RegRd,
    input [4:0] IF_ID_Rs,
    input [4:0] IF_ID_Rt
);
reg [1:0] A2, B2;
always @(*) begin
    if(EX_ME_RegWrite && EX_ME_RegRd != 0 && EX_ME_RegRd == IF_ID_Rs) A2 = 2'b00;
    else if(ME_WB_RegWrite && ME_WB_RegRd != 0 && ME_WB_RegRd == IF_ID_Rs) A2 = 2'b01;
    else A2 = 2'b10;
    if(EX_ME_RegWrite && EX_ME_RegRd != 0 && EX_ME_RegRd == IF_ID_Rt) B2 = 2'b00;
    else if(ME_WB_RegWrite && ME_WB_RegRd != 0 && ME_WB_RegRd == IF_ID_Rt) B2 = 2'b01;
    else B2 = 2'b10;
end
assign forwardA2 = A2;
assign forwardB2 = B2;

endmodule
/*WB-ID
if(ME_WB.RegWrite
and (ME_WB.RegRd != 0)
and (ME_WB.RegRd == IF_ID.RegRs)) ForwardA2 = 0

if(ME_WB.RegWrite
and (ME_WB.RegRd != 0)
and (ME_WB.RegRd == IF_ID.RegRt)) ForwardB2 = 0
*/
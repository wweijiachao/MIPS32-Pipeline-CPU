module ctrl_fwd_id(
    output forwardA2,
    output forwardB2,
    input ME_WB_RegWrite,
    input [4:0] ME_WB_RegRd,
    input [4:0] IF_ID_Rs,
    input [4:0] IF_ID_Rt
);
reg A2, B2;
always @(*) begin
    if(ME_WB_RegWrite && ME_WB_RegRd != 0 && ME_WB_RegRd == IF_ID_Rs) A2 = 0;
    else A2 = 1;
    if(ME_WB_RegWrite && ME_WB_RegRd != 0 && ME_WB_RegRd == IF_ID_Rt) B2 = 0;
    else B2 = 1;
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
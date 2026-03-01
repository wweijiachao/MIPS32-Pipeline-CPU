module ctrl_halt(
    output pc_ppl_write,
    output id_exe_flush,
    input LOAD,
    input ITP,
    input BEQ,
    input [4:0] ID_EX_Rd,
    input [4:0] ID_EX_Rt,
    input [4:0] IF_ID_Rs,
    input [4:0] IF_ID_Rt
);
reg w, f;
always @(*) begin
    if(BEQ && (ID_EX_Rd == IF_ID_Rs || ID_EX_Rd == IF_ID_Rt)) begin
        w = 1'b0;
        f = 1'b1;
    end else if(ITP) begin
        if(LOAD && (ID_EX_Rt == IF_ID_Rs)) begin
            w = 1'b0;
            f = 1'b1;
        end else begin
            w = 1'b1;
            f = 1'b0;
        end
    end else begin
        if(LOAD && (ID_EX_Rt == IF_ID_Rs || ID_EX_Rt == IF_ID_Rt)) begin
            w = 1'b0;
            f = 1'b1;
        end else begin
            w = 1'b1;
            f = 1'b0;
        end
    end
end
assign pc_ppl_write = w;
assign id_exe_flush = f;
endmodule
/*
if(ID_EX.MemRead
and (ID_EX.RegRt == IF_ID.RegRs/Rt))
stall
*/
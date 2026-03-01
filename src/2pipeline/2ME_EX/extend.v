module extend(in, out, s_extend);
input s_extend;
input [15:0] in;
output [31:0] out;

reg [31:0] tmp;
always @(*) begin
    if(in[15] == 1'b0)          // 如果是正数，则不论是否符号扩展，一律扩展0
        tmp = {16'b0, in};
    else begin                  // 如果是负数
        if(s_extend) begin
            tmp = {16'hffff, in};      // 如果是符号扩展，则扩1
        end else begin
            tmp = {16'b0, in};      // 非符号扩展，扩0
        end
    end
end
assign out = tmp;

endmodule
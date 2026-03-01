module mux4 #(parameter width = 32) (in_0, in_1, in_2, in_3, out, sel);
input [width - 1 : 0] in_0;
input [width - 1 : 0] in_1;
input [width - 1 : 0] in_2;
input [width - 1 : 0] in_3;
output [width - 1 : 0] out;
input [1:0] sel;

reg [width - 1 : 0] tmp;
always@(*) begin
    case(sel)
        2'b00:   tmp = in_0;
        2'b01:   tmp = in_1;
        2'b10:   tmp = in_2;
        2'b11:   tmp = in_3;
        // default: tmp = 0;
    endcase
end
assign out = tmp;

endmodule
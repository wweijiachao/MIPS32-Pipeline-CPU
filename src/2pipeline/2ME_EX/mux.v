module mux #(parameter width = 32) (in_0, in_1, out, sel);
input [width - 1 : 0] in_0;
input [width - 1 : 0] in_1;
output [width - 1 : 0] out;
input sel;

assign out = sel ? in_1 : in_0;

endmodule
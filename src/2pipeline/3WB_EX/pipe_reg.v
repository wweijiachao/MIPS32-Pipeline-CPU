module pipe_reg #(parameter width = 64)(
    output [width - 1 : 0]  pr_out,
    input                   clock,
    input                   reset,
    input  [width - 1 : 0]  pr_in
);

reg [width - 1 : 0] pr;
always @(posedge clock) begin
    if(!reset) begin
        pr <= 0;
    end else begin
        pr <= pr_in;
    end
end

assign pr_out = pr;

endmodule
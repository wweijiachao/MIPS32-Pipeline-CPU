module dff1 (
    input Clock, 
    input Data, 
    input Reset,  
    output reg Q);

    always @(posedge Clock) begin
        if(!Reset) begin
            Q <= 1'b0;
        end else begin
            Q <= Data;
        end 
    end

endmodule
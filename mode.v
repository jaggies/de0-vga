module mode(clk, out);
input clk;
output [3:0] out;
reg [3:0] out = 4'b1101;
always @ (posedge clk) begin
    out <= out + 4'b1;// increment counter
end
endmodule

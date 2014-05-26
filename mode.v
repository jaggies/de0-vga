module mode(clk, in, out);
input clk;
input in;
output [3:0] out;
reg [3:0] out = 4'b0000;
reg [31:0] s = 32'b0;
reg [10:0] cnt;
reg iclk;

always @ (posedge clk) begin
	cnt <= cnt + 11'd1;
	if (cnt == 11'd0) iclk <= ~iclk;
end

always @ (posedge iclk) begin
	if ((s == 32'b0) && in ) out <= out + 4'b1;
	s <= {s[31:1], in};
end
endmodule

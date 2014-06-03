module mode(
	input reset,
	input in,
	output reg [3:0] out);
	always @ (posedge in or posedge reset) begin
		if (reset)
			out <= 4'd0;
		else
			out <= out + 4'd1;
	end
endmodule

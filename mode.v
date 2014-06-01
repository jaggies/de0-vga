module mode(
	input clk,
	input in,
	output reg [3:0] out);

	wire inDebounced;
	Debounce db(clk, in, inDebounced);
	always @ (posedge inDebounced) begin
		out <= out + 4'd1;
	end
endmodule

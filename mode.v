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

module Debounce(input clk, input in, output reg out);
	reg [31:0] shift = 32'b0;
	reg [10:0] cnt;

	always @ (posedge clk) begin
		cnt <= cnt + 11'd1;
	end

	always @ (posedge clk) begin
		if (cnt == 0) begin
			if ((shift == 32'b0) || (shift == 32'hffffffff)) begin
				out <= shift[0];
			end
			shift <= {shift[30:0], in};
		end
	end
endmodule

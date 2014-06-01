module Debounce(input clk, input in, output reg out);
	parameter HISTORY = 4;
	reg [HISTORY-1:0] history = {HISTORY{1'b0}};
	always @ (posedge clk) begin
		if ((history == 0) || (history == {HISTORY{1'b1}})) begin
			out <= history[0];
		end
		history <= {history[HISTORY-2:0], in};
	end
endmodule

module pwm(
	input wire clk,
	input wire reset,
	output reg pwm
	);
	parameter WIDTH = 8;
	parameter VALUE = 128;
	reg [WIDTH-1:0] counter;
	always @ (posedge clk) begin
		if (reset) begin
			counter <= {WIDTH{1'b0}};
		end else begin
			counter <= counter +  {{(WIDTH-1){1'b0}}, 1'b1};
		end
		pwm <= counter < VALUE;
	end
	
endmodule

module Mandelbrot(
	input clk,
	input [11:0] x,
	input [11:0] y,
	output [7:0] result);

always @ (posedge clk) begin
	
end

endmodule

module MandelbrotIterate(
	input wire clk,
	input [31:0] zr_in, zi_in,
	input [31:0] cr, ci,
	output reg [31:0] zr_out, zi_out,
	output reg [7:0] count,
	output reg done);
	parameter FRACTION = 24;
	parameter MAX_ITER = 8;
	
	wire [31:0] four;
	assign four = {8'h04, {FRACTION{1'b0}}};

	function [31:0] mult(input [31:0] a, input [31:0] b);
		mult = (a * b) >> FRACTION;
	endfunction
	
	reg [31:0] zr, zi, zr2, zi2;
	always @ (posedge clk) begin
		// z = z^2 + c
		if (!done) begin
			zr2 = mult(zr_in, zr_in);
			zi2 = mult(zi_in, zi_in);
			zr_out <= zr2 - zi2 + cr;
			zi_out <= mult(zr_in << 1, zi_in) + ci;
			done <= count >= MAX_ITER || ((zr2 + zi2) > four);
			count <= count + 8'd1;
		end
	end
endmodule


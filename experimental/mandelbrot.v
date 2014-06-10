module Mandelbrot(
	input clk,
	input [11:0] x,
	input [11:0] y,
	output [7:0] result);
	parameter PIPE_LEN = 4;
	
wire [31:0] zr [PIPE_LEN+1];
wire [31:0] zi [PIPE_LEN+1];
wire [31:0] cr [PIPE_LEN+1];
wire [31:0] ci [PIPE_LEN+1];

wire [7:0] count [PIPE_LEN+1];
wire done[PIPE_LEN+1];

assign cr[0] = {x, 20'd0};
assign ci[0] = {y, 20'd0};
assign zr[0] = 0; // always zero for first iteration
assign zi[0] = 0;
assign count[0] = 0;
assign done[0] = 1'b0;
assign result = count[PIPE_LEN];

MandelbrotIterate mb0(clk, !done[0], cr[0], ci[0], cr[1], ci[1], zr[0], zi[0], zr[1], zi[1], count[0], count[1], done[1]);
MandelbrotIterate mb1(clk, !done[1], cr[1], ci[1], cr[2], ci[2], zr[1], zi[1], zr[2], zi[2], count[1], count[2], done[2]);
MandelbrotIterate mb2(clk, !done[2], cr[2], ci[2], cr[3], ci[3], zr[2], zi[2], zr[3], zi[3], count[2], count[3], done[3]);
MandelbrotIterate mb3(clk, !done[3], cr[3], ci[3], cr[4], ci[4], zr[3], zi[3], zr[4], zi[4], count[3], count[4], done[4]);
endmodule

module MandelbrotIterate(
	input wire clk,
	input wire en,
	input [31:0] cr_in, 
	input [31:0] ci_in,
	output reg [31:0] cr_out, 
	output reg [31:0] ci_out,
	input [31:0] zr_in, 
	input [31:0] zi_in,
	output reg [31:0] zr_out, 
	output reg [31:0] zi_out,
	input wire [7:0] count_in,
	output reg [7:0] count_out,
	output reg done);
	parameter FRACTION = 24;
	parameter MAX_ITER = 8;
	
	wire [31:0] four;
	assign four = {8'h04, {FRACTION{1'b0}}};

	function [31:0] mult(input [31:0] a, input [31:0] b);
		mult = (a * b) >> FRACTION;
	endfunction
	
	wire [31:0] zr2, zi2;
	assign zr2 = mult(zr_in, zr_in);
	assign zi2 = mult(zi_in, zi_in);
	always @ (posedge clk) begin
		// z = z^2 + c
		if (en) begin
			cr_out <= cr_in;
			ci_out <= ci_in;
			zr_out <= zr2 - zi2 + cr_in;
			zi_out <= mult(zr_in << 1, zi_in) + ci_in;
			done <= (count_in+1) >= MAX_ITER || ((zr2 + zi2) > four);
			count_out <= count_in + 8'd1;
		end
	end
endmodule


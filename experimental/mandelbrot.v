module Mandelbrot(
	input clk,
	input [11:0] x,
	input [11:0] y,
	output [7:0] result);
	parameter PIPE_LEN = 32;
	parameter FRACTION = 24;
	parameter XRES = 1024;
	parameter YRES = 768;

wire signed [31:0] zr [0:PIPE_LEN];
wire signed [31:0] zi [0:PIPE_LEN];
wire signed [31:0] cr [0:PIPE_LEN];
wire signed [31:0] ci [0:PIPE_LEN];

wire [7:0] count [0:PIPE_LEN];
wire en[0:PIPE_LEN];

reg signed [31:0] cr0;
reg signed [31:0] ci0;

assign cr[0] = {x[10:0], 15'd0} - {2<<FRACTION};
assign ci[0] = {y[10:0], 15'd0} - {1<<FRACTION};
assign zr[0] = 0; // always zero for first iteration
assign zi[0] = 0;
assign count[0] = 0;
assign en[0] = 1'b1;
assign result = count[PIPE_LEN];

wire signed [31:0] zr_min;
wire signed [31:0] zr_max;
wire signed [31:0] zi_min;
wire signed [31:0] zi_max;
wire signed [31:0] zr_inc;
wire signed [31:0] zi_inc;

assign zr_min = {-8'd2, {FRACTION{1'b0}}};
assign zr_max = {8'd1, {FRACTION{1'b0}}};
assign zi_min = {-8'd1, {FRACTION{1'b0}}}; // -1.25
assign zi_max = {8'd1, {FRACTION{1'b0}}}; // 1.25
assign zr_inc = (zr_max - zr_min) / XRES;
assign zi_inc = (zi_max - zi_min) / YRES;

always @ (posedge clk) begin
	cr0 <= x == 0 ? zr_min : (cr0 + zr_inc);
	ci0 <= y == 0 ? zi_min : (ci0 + zi_inc);
end

genvar i;
generate
	for (i = 0; i < PIPE_LEN; i = i + 1) begin: boo
		MandelbrotIterate mand(clk, en[i], cr[i], ci[i], cr[i+1], ci[i+1], zr[i], zi[i], zr[i+1], zi[i+1], count[i], count[i+1], en[i+1]);
			defparam	mand.FRACTION = FRACTION;
	end
endgenerate

endmodule

module MandelbrotIterate(
	input wire clk,
	input wire en_in,
	input signed [31:0] cr_in, 
	input signed[31:0] ci_in,
	output reg signed [31:0] cr_out, 
	output reg signed [31:0] ci_out,
	input signed [31:0] zr_in, 
	input signed [31:0] zi_in,
	output reg signed [31:0] zr_out, 
	output reg signed [31:0] zi_out,
	input wire [7:0] count_in,
	output reg [7:0] count_out,
	output reg en_out);
	parameter FRACTION;
	parameter MAX_ITER=128;
	
	wire [31:0] four;
	assign four = {8'h04, {FRACTION{1'b0}}};

	function signed [31:0] mult(input signed [31:0] a, input signed [31:0] b);
		reg signed [63:0] tmp = (a * b) >>> FRACTION;
		mult = tmp[31:0];
	endfunction

	wire signed [31:0] zr2, zi2;
	assign zr2 = mult(zr_in, zr_in); // TODO: Use initial condition to assume these are 0
	assign zi2 = mult(zi_in, zi_in);
	always @ (posedge clk) begin
		// z = z^2 + c
		cr_out <= cr_in;
		ci_out <= ci_in;
		zr_out <= zr2 - zi2 + cr_in;
		zi_out <= mult(zr_in << 1, zi_in) + ci_in;
		en_out <= en_in && (count_in < MAX_ITER) && ((zr2 + zi2) < four);
		count_out <= en_in ? (count_in + 8'd1) : count_in;
	end
endmodule


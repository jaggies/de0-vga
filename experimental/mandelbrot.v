module Mandelbrot(
	input clk,
	input signed [U_WIDTH-1:0] x,
	input signed [V_WIDTH-1:0] y,
	output [COUNT_SIZE-1:0] result);
	parameter U_WIDTH = 12;
	parameter V_WIDTH = 12;
	parameter WORD_SIZE = 18;
	parameter COUNT_SIZE = 8;
	parameter PIPE_LEN = 64;
	parameter UNIT_WIDTH = 6; // minimum of 6-bit whole numbers
	parameter FRACTION = WORD_SIZE-UNIT_WIDTH;
	parameter MAX_ITER = 128;
	parameter XRES = 1024;
	parameter YRES = 768;

wire signed [WORD_SIZE-1:0] zr [0:PIPE_LEN];
wire signed [WORD_SIZE-1:0] zi [0:PIPE_LEN];
wire signed [WORD_SIZE-1:0] cr [0:PIPE_LEN];
wire signed [WORD_SIZE-1:0] ci [0:PIPE_LEN];

wire [COUNT_SIZE-1:0] count [0:PIPE_LEN];
wire en[0:PIPE_LEN];

reg signed [WORD_SIZE-1:0] cr0;
reg signed [WORD_SIZE-1:0] ci0;

assign cr[0] = (x << (FRACTION - (U_WIDTH - UNIT_WIDTH/2))) - {2<<FRACTION};
assign ci[0] = (y << (FRACTION - (V_WIDTH - UNIT_WIDTH/2))) - {1<<FRACTION};
assign zr[0] = 0; // always zero for first iteration
assign zi[0] = 0;
assign count[0] = 0;
assign en[0] = 1'b1;
assign result = count[PIPE_LEN];

wire signed [WORD_SIZE-1:0] zr_min;
wire signed [WORD_SIZE-1:0] zr_max;
wire signed [WORD_SIZE-1:0] zi_min;
wire signed [WORD_SIZE-1:0] zi_max;
wire signed [WORD_SIZE-1:0] zr_inc;
wire signed [WORD_SIZE-1:0] zi_inc;

assign zr_min = -'sd2 << FRACTION;
assign zr_max = 'sd1 << FRACTION;
assign zi_min = -'sd1 << FRACTION;
assign zi_max = 'sd1 << FRACTION;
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
			defparam	mand.MAX_ITER = MAX_ITER;
			defparam	mand.COUNT_SIZE = COUNT_SIZE;
			defparam	mand.WORD_SIZE = WORD_SIZE;
	end
endgenerate

endmodule

module MandelbrotIterate(
	input wire clk,
	input wire en_in,
	input signed [WORD_SIZE-1:0] cr_in, ci_in,
	output reg signed [WORD_SIZE-1:0] cr_out, ci_out,
	input signed [WORD_SIZE-1:0] zr_in, zi_in,
	output reg signed [WORD_SIZE-1:0] zr_out, zi_out,
	input wire [COUNT_SIZE-1:0] count_in,
	output reg signed [COUNT_SIZE-1:0] count_out,
	output reg en_out);
	parameter FRACTION;
	parameter MAX_ITER;
	parameter COUNT_SIZE;
	parameter WORD_SIZE;
	
	wire [WORD_SIZE-1:0] four;
	assign four = {8'h04, {FRACTION{1'b0}}};

	function signed [WORD_SIZE-1:0] mult(input signed [WORD_SIZE-1:0] a, input signed [WORD_SIZE-1:0] b);
		reg signed [(2*WORD_SIZE)-1:0] tmp = (a * b) >>> FRACTION;
		mult = tmp[WORD_SIZE-1:0];
	endfunction

	wire signed [WORD_SIZE-1:0] zr2, zi2;
	assign zr2 = mult(zr_in, zr_in);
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


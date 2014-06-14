// A 256-entry LUT for palettized graphics
module lut256(
	// CPU interface
	input cpuClk,
	input en,
	input [7:0] cpuAddr,
	input [31:0] cpuDataIn,
	output wire [31:0] cpuDataOut,
	input cpuRead,
	input cpuWrite,

	// Video interface
	input wire dotclk,
	input wire [7:0] index,
	output wire [7:0] red,
	output wire [7:0] grn,
	output wire [7:0] blu,
	input wire [1:0] overlay
	);

	reg [31:0] data;
	assign cpuDataOut = en ? data : 32'hzzzzzzzz;

	always @ (posedge cpuClk) begin
		if (cpuRead)
			data <= 32'd0; // TODO: actually read from RAM
	end

	// TODO: support reading LUT
	wire [7:0] rlut, glut, blut;
	wire [23:0] ovl[4];
	assign ovl[0] = 24'hff0000; // unused
	assign ovl[1] = 24'hff0000;
	assign ovl[2] = 24'h00ff00;
	assign ovl[3] = 24'hffffff;
	LutRam lutRam(
		.d(cpuDataIn[23:0]),
		.q({rlut, glut, blut}),
		.write_address(cpuAddr),
		.read_address(index),
		.we(cpuWrite && en),
		.clk1(cpuClk),
		.clk2(dotclk));
		defparam lutRam.ADDR_SIZE = 8;
		defparam lutRam.WORD_SIZE = 24;
		defparam lutRam.MEM_SIZE = 256;

	reg [23:0] value;
	assign {red, grn, blu} = value;
	always @ (posedge dotclk) begin
		value <= (overlay != 2'b0) ? ovl[overlay] : {rlut, glut, blut};
	end

endmodule

module LutRam(
	output reg [WORD_SIZE-1:0] q,
	input [WORD_SIZE-1:0] d,
	input [ADDR_SIZE-1:0] write_address, read_address,
	input we, clk1, clk2
);
parameter ADDR_SIZE;
parameter WORD_SIZE;
parameter MEM_SIZE;

reg [WORD_SIZE-1:0] mem [0 : MEM_SIZE-1] /* synthesis ram_init_file="vga/rgb332.mif",ramstyle="no_rw_check" */;

always @ (posedge clk1) begin
	if (we) mem[write_address] <= d;
end

always @ (posedge clk2) begin
	q <= mem[read_address];
end

endmodule

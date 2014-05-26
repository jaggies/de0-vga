// A 256-entry LUT for palettized graphics
module lut256(
	// CPU interface
	input cpuClk,
	input en,
	input [7:0] cpuAddr,
	input [31:0] cpuDataIn,
	output reg [31:0] cpuDataOut,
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

	always @ (posedge cpuClk) begin
		if (cpuRead)
			cpuDataOut <= 32'd0; // TODO: actually read from RAM
	end

	// TODO: support reading LUT
//	dual_clock_ram lutRam(
//		.d(cpuDataIn[23:0]),
//		.q({red, grn, blu}),
//		.write_address(cpuAddr),
//		.read_address(index),
//		.we(cpuWrite && en),
//		.clk1(cpuClk),
//		.clk2(dotclk));
//		defparam lutRam.ADDR_SIZE = 8;
//		defparam lutRam.WORD_SIZE = 24;
//		defparam lutRam.MEM_SIZE = 256;

	// Create initial LUT for testing...
	wire [23:0] mem[256];
	wire [23:0] ovl[4];
	assign ovl[0] = 24'hff0000; // unused
	assign ovl[1] = 24'h00ff00;
	assign ovl[2] = 24'h0000ff;
	assign ovl[3] = 24'hffffff;
	genvar i;
	generate
		for (i = 0; i < 256; i = i + 1) begin:dummy
			// assign mem[i] = {i[7:0], i[7:0], i[7:0]}; // gray ramp
			assign mem[i] = { {i[7:5], 5'd0}, {i[4:2], 5'd0}, {i[1:0], 6'd0}}; // RGB 332
		end
	endgenerate

	reg [23:0] value;
	assign {red, grn, blu} = value;
	always @ (posedge dotclk) begin
		value <= (overlay != 2'b0) ? ovl[overlay] : mem[index];
	end

endmodule

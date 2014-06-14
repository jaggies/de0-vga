module vgaText(
	input dotclk,
	input cpu_clk,
	input [ADDR_SIZE-1:0] cpuAddr,
	input [WORD_SIZE-1:0] cpuDataIn,
	output [WORD_SIZE-1:0] cpuDataOut,
	input en,
	input write,
	input read,
	input test,
	input [11:0] rasterX,
	input [11:0] rasterY,
	output videoOut);
parameter ADDR_SIZE = 14;
parameter FONT_HEIGHT = 16;
parameter WORD_SIZE = 8;
parameter FONT8 = 0; // Set to 1 for proper 8x16 indexing
localparam MEM_SIZE = 120*75; // enough for 120x75 == 1920x1200

// TODO: Move address calculation to font file...
wire [ADDR_SIZE-1:0] videoTextAddr;
assign videoTextAddr = {rasterY[10:4], rasterX[10:4-FONT8]};

// TODO: Actually read from RAM
assign cpuDataOut = (en && read) ? 8'h2e : {WORD_SIZE{1'bz}};

wire [7:0] videoTextData;

reg [WORD_SIZE-1:0] char;
always @ (posedge dotclk) begin
	case (test)
		1'b0: char <= videoTextData;
		1'b1: char <= {rasterY[7:4], rasterX[7:4]};
	endcase
end

font16x16 text( //font8x16 text(
	.clk(dotclk), 
	.char(char), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.fontBit(videoOut)
	);

dual_clock_ram ram(
	.d(cpuDataIn[7:0]),
	.q(videoTextData),
	.write_address(cpuAddr[ADDR_SIZE-1:0]),
	.read_address(videoTextAddr),
	.we(write && en),
	.clk1(cpu_clk),
	.clk2(dotclk));
	defparam ram.ADDR_SIZE = ADDR_SIZE;
	defparam ram.WORD_SIZE = WORD_SIZE;
	defparam ram.MEM_SIZE = MEM_SIZE;

endmodule

module dual_clock_ram(
	output reg [WORD_SIZE-1:0] q,
	input [WORD_SIZE-1:0] d,
	input [ADDR_SIZE-1:0] write_address, read_address,
	input we, clk1, clk2
);
parameter ADDR_SIZE;
parameter WORD_SIZE;
parameter MEM_SIZE;

reg [WORD_SIZE-1:0] mem [0 : MEM_SIZE-1] /* synthesis ramstyle = "no_rw_check" */;

always @ (posedge clk1) begin
	if (we) mem[write_address] <= d;
end

always @ (posedge clk2) begin
	q <= mem[read_address];
end

endmodule

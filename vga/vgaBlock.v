module VgaBlock(
	input reset,

	// CPU interface for registers and text memory
	input cpuClk,
	input cs_lut,
	input cs_text,
	input [ADDR_SIZE-1:0] cpuAddr,
	input [WORD_SIZE-1:0] cpuDataIn, // from CPU
	output [WORD_SIZE-1:0] cpuDataOut, // to CPU
	input cpuRead,
	input cpuWrite,

	// Memory interface
	output reg [ADDR_SIZE-1:0] videoAddr,
	input wire [WORD_SIZE-1:0] videoData,
	output wire videoRead,
	input wire stall,

	// Video interface
	input dotclk,
	input [1:0] overlay,
	output wire [11:0] x,
	output wire [11:0] y,
	output reg [COLOR_DEPTH-1:0] red,
	output reg [COLOR_DEPTH-1:0] grn,
	output reg [COLOR_DEPTH-1:0] blu,
	output wire hsync,
	output wire vsync,
	output wire blank_n,
	output wire sync_n,

	// Testing
	input [3:0] test
);
	parameter COLOR_DEPTH = 8;
	parameter VGA_MODE;
	parameter ADDR_SIZE;
	parameter WORD_SIZE;
	parameter ZOOM_SIZE = 8; // number of zoom bits
	parameter SYNC_ON_GREEN = 0;

	localparam [COLOR_DEPTH-1:0] COLOR_BLACK = {COLOR_DEPTH{1'b0}};
	localparam [COLOR_DEPTH-1:0] COLOR_WHITE = {COLOR_DEPTH{1'b1}};

	wire [COLOR_DEPTH-1:0] testRed, testGrn, testBlu; // test pattern color
	wire [COLOR_DEPTH-1:0] frameRed, frameGrn, frameBlu; // framebuffer color

	assign videoRead = 1'd1; // TODO: should be 1 only to fill the video FIFO

	// TODO: Make these CPU-accessible registers
	wire [11:0] hpix, hstart, hend, htotal;
	wire [11:0] vpix, vstart, vend, vtotal;
	wire hsync_int;
	wire vsync_int;

	reg [ZOOM_SIZE-1:0] hzoom = 8'hff;
	reg [ZOOM_SIZE-1:0] vzoom = 8'hff;

	reg visible; // synchronous version of visibility
	wire visible_w;
	wire textOverlay;
	assign blank_n = visible;
	assign sync_n = SYNC_ON_GREEN ? !(hsync_int ^ vsync_int) : 1'b0; // composite sync for ADV7125 (0 = disabled)
	assign hsync = SYNC_ON_GREEN ? 1'b0 : hsync_int;
	assign vsync = SYNC_ON_GREEN ? 1'b0 : vsync_int;

	reg [ZOOM_SIZE-1:0] zincr = 1;
	always @(posedge vsync_int) begin
		if (hzoom == 0) zincr = 8'b1;
		else if (hzoom == 8'hff) zincr = -8'b1;
		if (test > 15) begin
			hzoom <= hzoom + zincr;
			vzoom <= vzoom + zincr;
		end
	end

	always @ (posedge dotclk) begin
		if (x == hpix && y == vpix) videoAddr <= 32'd0;
		else if (visible) videoAddr <= videoAddr + 32'd1; // TODO: increment this based on BPP
	end

	lut256 lut(
		.cpuClk(cpuClk),
		.en(cs_lut),
		.cpuAddr(cpuAddr[7:0]),
		.cpuDataIn(cpuDataIn),
		.cpuDataOut(cpuDataOut),
		.cpuRead(cpuRead),
		.cpuWrite(cpuWrite),
		.dotclk(dotclk),
		.index(0), // videoAddr[7:0]), // TODO
		.overlay(textOverlay ? 2'd3 : overlay),
		.red(frameRed),
		.grn(frameGrn),
		.blu(frameBlu)
	);

	vgaTiming timing(
		.dotclk(dotclk), 
		.reset(reset),
		.hzoom(hzoom),
		.vzoom(vzoom),
		.hpix(hpix),
		.hstart(hstart),
		.hend(hend),
		.htotal(htotal),
		.vpix(vpix),
		.vstart(vstart),
		.vend(vend),
		.vtotal(vtotal), 
		.x(x), 
		.y(y), 
		.visible(visible_w), 
		.hsync(hsync_int),
		.vsync(vsync_int)
		);

	vgaText text(
		.dotclk(dotclk),
		.cpu_clk(cpuClk),
		.cpuAddr(cpuAddr[15:2]),
		.cpuDataIn(cpuDataIn[7:0]),
		.cpuDataOut(cpuDataOut[7:0]),
		.en(cs_text),
		.write(cpuWrite),
		.read(cpuRead),
		.test(test == 4'b1100),
		.rasterX(x),
		.rasterY(y),
		.videoOut(textOverlay));

	// This should be replaced with register storage. Right now it's used to declare modelines...
	vgaModes vgaMode(
		.mode(VGA_MODE),
		.hpix(hpix),
		.hstart(hstart),
		.hend(hend),
		.htotal(htotal),
		.vpix(vpix),
		.vstart(vstart),
		.vend(vend),
		.vtotal(vtotal)
		);

	defparam test1.COLOR_DEPTH = COLOR_DEPTH;
	vgaTest test1(
		.clk(dotclk),
		.testMode(test),
		.xres(hpix),
		.yres(vpix),
		.x(x), 
		.y(y), 
		.r(testRed), 
		.g(testGrn), 
		.b(testBlu)
		);

	always @(posedge dotclk) begin
		red <= visible ? ((test == 4'b0 ? frameRed : testRed)) : COLOR_BLACK;
		grn <= visible ? ((test == 4'b0 ? frameGrn : testGrn)) : COLOR_BLACK;
		blu <= visible ? ((test == 4'b0 ? frameBlu : testBlu)) : COLOR_BLACK;
		visible <= visible_w;
	end

endmodule


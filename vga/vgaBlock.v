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
	input wire [ZOOM_SIZE-1:0] hzoom,
	input wire [ZOOM_SIZE-1:0] vzoom,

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

	reg visible; // synchronous version of visibility
	wire visible_w;
	wire textOverlay;
	assign blank_n = visible;
	assign sync_n = SYNC_ON_GREEN ? !(hsync_int ^ vsync_int) : 1'b0; // composite sync for ADV7125 (0 = disabled)
	assign hsync = SYNC_ON_GREEN ? 1'b0 : hsync_int;
	assign vsync = SYNC_ON_GREEN ? 1'b0 : vsync_int;

	// TODO: make these into CPU-accessible registers
	reg [31:0] BASE_ADDRESS = 32'h00000000;
	reg [11:0] ROW_STRIDE = 12'd512;

	reg [31:0] rowAddress = 0;
	reg [11:0] lastY = -12'd1;
	reg [11:0] lastX = -12'd1;

	always @ (posedge dotclk) begin
		// TODO: reduce video bandwidth by only fetching pixels when necessary for zoom.
		if (vsync) begin
			videoAddr <= BASE_ADDRESS;
			rowAddress <= BASE_ADDRESS;
		end else if (hsync) begin
			if (lastY != y) begin
				rowAddress <= rowAddress + ROW_STRIDE;
			end
			videoAddr <= rowAddress;
			lastY <= y;
		end else if (visible) begin
			if (lastX != x) begin
				videoAddr <= videoAddr + videoAddrIncr;
			end
			lastX <= x;
		end
		// videoAddr <= {y[8:0], x[8:0]};
	end

	wire [3:0] videoAddrIncr;
	VideoMux videoMux(
		.cpuClk(cpuClk),
		.cs_lut(cs_lut),
		.cpuAddr(cpuAddr[7:0]),
		.cpuDataIn(cpuDataIn),
		.cpuDataOut(cpuDataOut),
		.cpuRead(cpuRead),
		.cpuWrite(cpuWrite),
		.dotclk(dotclk),
		.overlay(textOverlay ? 2'd3 : overlay),
		.videoAddr(videoAddr),
		.videoData(videoData),
		.red(frameRed),
		.green(frameGrn),
		.blue(frameBlu),
		.videoAddrIncr(videoAddrIncr)
		//.alpha(frameAlpha)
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


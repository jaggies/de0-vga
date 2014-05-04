module vgaBlock(
	input reset,

	// CPU interface
	input cpu_clk,
	input cpu_we,
	input cpu_oe,
	input [ADDR_SIZE-1:0] cpu_addr,
	input [WORD_SIZE-1:0] cpu_data,

	// Video interface
	input dotclk,
	input overlay,
	output wire [11:0] x,
	output wire [11:0] y,
	output reg [COLOR_DEPTH-1:0] red,
	output reg [COLOR_DEPTH-1:0] grn,
	output reg [COLOR_DEPTH-1:0] blu,
	output wire hsync,
	output wire vsync,
	output wire blank_n,
	output wire sync_n,

	// SDRAM interface
	input wire sd_clk,
	inout wire [15:0] sd_data,
	output wire [12:0] sd_addr,
	output wire [1:0] sd_dqm,
	output wire [1:0] sd_ba,
	output wire sd_cs,
	output wire sd_we,
	output wire sd_ras,
	output wire sd_cas,

	// Testing
	input [3:0] test
);
	parameter COLOR_DEPTH = 8;
	parameter VGA_MODE = 5;
	parameter ADDR_SIZE = 24;
	parameter WORD_SIZE = 16;
	parameter ZOOM_SIZE = 8; // number of zoom bits
	parameter SYNC_ON_GREEN = 0;

	localparam [COLOR_DEPTH-1:0] COLOR_BLACK = {COLOR_DEPTH{1'b0}};
	localparam [COLOR_DEPTH-1:0] COLOR_WHITE = {COLOR_DEPTH{1'b1}};

	wire [COLOR_DEPTH-1:0] testRed, testGrn, testBlu; // test pattern color
	wire [COLOR_DEPTH-1:0] frameRed, frameGrn, frameBlu; // framebuffer color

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

	defparam mem.COLOR_DEPTH = COLOR_DEPTH;
	defparam mem.ADDR_SIZE = ADDR_SIZE;
	defparam mem.WORD_SIZE = WORD_SIZE;

	reg [ZOOM_SIZE-1:0] zincr = 1;
	always @(posedge vsync_int) begin
		if (hzoom == 0) zincr = 8'b1;
		else if (hzoom == 8'hff) zincr = -8'b1;
		if (test > 15) begin
			hzoom <= hzoom + zincr;
			vzoom <= vzoom + zincr;
		end
	end

	vgaMemory mem(
		.reset(reset),
		.dotclk(dotclk),
		.cpu_clk(cpu_clk),
		.cpu_we(cpu_we),
		.cpu_oe(cpu_oe),
		.cpu_addr(cpu_addr),
		.cpu_data(cpu_data),
		.sd_clk(sd_clk),
		.sd_data(sd_data),
		.sd_addr(sd_addr),
		.sd_dqm(sd_dqm),
		.sd_ba(sd_ba),
		.sd_cs(sd_cs),
		.sd_we(sd_we),
		.sd_ras(sd_ras),
		.sd_cas(sd_cas),
		.rasterX(x),
		.rasterY(y),
		.visible(visible),
		.newFrame(vsync),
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
	
	vgaText text (
		.dotclk(dotclk),
		.cpu_clk(cpu_clk),
		.addr(cpu_addr),
		.data(cpu_data),
		.cs(0),
		.we(cpu_we),
		.oe(cpu_oe),
		.test(test == 4'b1100),
		.rasterX(x),
		.rasterY(y),
		.videoOut(textOverlay));

	// This should be replaced with register storage. Right now it's used to declare modelines...
	vgaModes	vgaMode(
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
		red <= visible ? ((overlay||textOverlay) ? COLOR_WHITE : (test == 4'b0 ? frameRed : testRed)) : COLOR_BLACK;
		grn <= visible ? ((overlay||textOverlay) ? COLOR_WHITE : (test == 4'b0 ? frameGrn : testGrn)) : COLOR_BLACK;
		blu <= visible ? ((overlay||textOverlay) ? COLOR_WHITE : (test == 4'b0 ? frameBlu : testBlu)) : COLOR_BLACK;
		visible <= visible_w;
	end

endmodule


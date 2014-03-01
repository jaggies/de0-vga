module vga_block(
	input dotclk,
	input reset,
	input overlay,
	input [2:0] mode,
	input [COLOR_DEPTH-1:0] ired,
	input [COLOR_DEPTH-1:0] igrn,
	input [COLOR_DEPTH-1:0] iblu,
	input [3:0] test,
	output wire [11:0] x,
	output wire [11:0] y,
	output reg visible,
	output reg [COLOR_DEPTH-1:0] red,
	output reg [COLOR_DEPTH-1:0] grn,
	output reg [COLOR_DEPTH-1:0] blu,
	output wire hsync,
	output wire vsync
);
	parameter COLOR_DEPTH = 2;
	parameter VGA_MODE = 5;
	parameter [COLOR_DEPTH-1:0] COLOR_BLACK = 0;
	parameter [COLOR_DEPTH-1:0] COLOR_WHITE = {COLOR_DEPTH{1'b1}};

	wire [COLOR_DEPTH-1:0] testRed, testGreen, testBlue;

	// TODO: Make these CPU-accessible registers
	wire [11:0] hpix, hstart, hend, htotal;
	wire [11:0] vpix, vstart, vend, vtotal;

	wire visible_w;
	wire textOverlay;

	vgaTiming timing(
		.dotclk(dotclk), 
		.reset(reset),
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
		.hsync(hsync),
		.vsync(vsync)
		);
	
	vgaText textCtl(
		.dotclk(dotclk),
		.cpu_clk(dotclk),
		.addr(0),
		//.data(cpu_data),
		.cs(0),
		.we(0),
		.oe(0),
		.test(test == 4'b1100),
		.rasterX(x),
		.rasterY(y),
		.videoOut(textOverlay));

	vgaModes	vgaMode(
		.mode(mode),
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
		.g(testGreen), 
		.b(testBlue)
		);

	always @(posedge dotclk) begin
		red <= visible ? ((overlay||textOverlay) ? COLOR_WHITE : (test != 4'b0 ? testRed : ired)) : COLOR_BLACK;
		grn <= visible ? ((overlay||textOverlay) ? COLOR_WHITE : (test != 4'b0 ? testGreen : igrn)) : COLOR_BLACK;
		blu <= visible ? ((overlay||textOverlay) ? COLOR_WHITE : (test != 4'b0 ? testBlue : iblu)) : COLOR_BLACK;
		visible <= visible_w;
	end

endmodule


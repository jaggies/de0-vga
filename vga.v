module vga_block(dotclk, reset, overlay, mode, ired, igrn, iblu, test, x, y, visible, red, grn, blu, hsync, vsync);
	parameter COLOR_DEPTH = 2;
	parameter VGA_MODE = 5;
	parameter [COLOR_DEPTH-1:0] COLOR_BLACK = 0;
	parameter [COLOR_DEPTH-1:0] COLOR_WHITE = {COLOR_DEPTH{1'b1}};

	input dotclk, reset, overlay;
	input [2:0] mode;
	input [COLOR_DEPTH-1:0] ired, igrn, iblu;
	input [3:0] test;
	output wire [11:0] x;
	output wire [11:0] y;
	output reg visible;
	output wire [COLOR_DEPTH-1:0] red, grn, blu;
	output wire hsync;
	output wire vsync;
	
	wire [COLOR_DEPTH-1:0] testRed, testGreen, testBlue;
	reg [COLOR_DEPTH-1:0] _red, _grn, _blu;
	
	// TODO: Make these CPU-accessible registers
	wire [11:0] hpix, hstart, hend, htotal;
	wire [11:0] vpix, vstart, vend, vtotal;
	
	wire visible_w;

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
		
	vgaTest test1(
		.clk(dotclk),
		.testMode(test), 
		.x(x), 
		.y(y), 
		.r(testRed), 
		.g(testGreen), 
		.b(testBlue)
		);
		
	defparam test1.COLOR_DEPTH = COLOR_DEPTH;
	defparam test1.XRES = 1920;
	defparam test1.YRES = 1080;

	assign red = _red;
	assign grn = _grn;
	assign blu = _blu;
	always @(posedge dotclk) begin
		_red <= visible ? (overlay ? COLOR_WHITE : (test != 4'b0 ? testRed : ired)) : COLOR_BLACK;
		_grn <= visible ? (overlay ? COLOR_WHITE : (test != 4'b0 ? testGreen : igrn)) : COLOR_BLACK;
		_blu <= visible ? (overlay ? COLOR_WHITE : (test != 4'b0 ? testBlue : iblu)) : COLOR_BLACK;
		visible <= visible_w;
	end
	
endmodule


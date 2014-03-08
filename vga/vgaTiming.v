module vgaTiming(dotclk, reset, 
	 hpix, hstart, hend, htotal,
	 vpix, vstart, vend, vtotal,
	 x, y, visible, hsync, vsync);
	input dotclk;
	input reset;
	output wire [11:0] x;
   output wire [11:0] y;
	output wire visible;
	output wire hsync, vsync;

	input wire [11:0] hpix, hstart, hend, htotal;
	input wire [11:0] vpix, vstart, vend, vtotal;
	
	wire _xvis, _yvis, _newline, _newframe;
	assign visible = _xvis & _yvis;

	vgaSync h(
		.dotclk(dotclk), 
		.reset(reset), 
		.enable(1'b1),
		.npixels(hpix),
		.s_start(hstart),
		.s_end(hend),
		.lineend(htotal),
		.count(x),
		.sync(hsync),
		.tc(_newline),
		.visible(_xvis)
		);
	
	vgaSync v(
		.dotclk(dotclk), 
		.reset(reset), 
		.enable(_newline),
		.npixels(vpix),
		.s_start(vstart),
		.s_end(vend),
		.lineend(vtotal),
		.count(y),
		.sync(vsync),
		.tc(_newframe),
		.visible(_yvis)
		);
	
endmodule


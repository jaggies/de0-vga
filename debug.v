module debug(
	input clk,
	input en,
	input [11:0] rasterX,
	input [11:0] rasterY,
	input [DATA0_WIDTH-1:0] data0,
	output videoOut);
parameter DATA0_WIDTH = 8;
parameter DATA0_X = 0;
parameter DATA0_Y = 0;
	
defparam _data0.BITS = DATA0_WIDTH;
defparam _data0.XSTART = DATA0_X; 
defparam _data0.YSTART = DATA0_Y;

hex2vid _data0(
	.en(en), 
	.data(data0), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(videoOut));

endmodule

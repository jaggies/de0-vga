module debug(
	input clk,
	input en,
	input [11:0] rasterX,
	input [11:0] rasterY,
	input [DATA0_WIDTH-1:0] data0,
	input [DATA1_WIDTH-1:0] data1,
	input [DATA2_WIDTH-1:0] data2,
	input [DATA3_WIDTH-1:0] data3,
	output videoOut);
	
parameter DATA0_WIDTH = 8; parameter DATA0_X = 0; parameter DATA0_Y = 0;
parameter DATA1_WIDTH = 8; parameter DATA1_X = 0; parameter DATA1_Y = 0;
parameter DATA2_WIDTH = 8; parameter DATA2_X = 0; parameter DATA2_Y = 0;
parameter DATA3_WIDTH = 8; parameter DATA3_X = 0; parameter DATA3_Y = 0;

wire v0, v1, v2, v3;

assign videoOut = v0 | v1 | v2 | v3;

defparam _data0.BITS = DATA0_WIDTH;
defparam _data0.XSTART = DATA0_X; 
defparam _data0.YSTART = DATA0_Y;
hex2vid _data0(
	.en(en), 
	.data(data0), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v0));

defparam _data1.BITS = DATA1_WIDTH;
defparam _data1.XSTART = DATA1_X; 
defparam _data1.YSTART = DATA1_Y;
hex2vid _data1(
	.en(en), 
	.data(data1), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v1));

defparam _data2.BITS = DATA1_WIDTH;
defparam _data2.XSTART = DATA2_X; 
defparam _data2.YSTART = DATA2_Y;
hex2vid _data2(
	.en(en), 
	.data(data2), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v2));

defparam _data3.BITS = DATA3_WIDTH;
defparam _data3.XSTART = DATA3_X; 
defparam _data3.YSTART = DATA3_Y;
hex2vid _data3(
	.en(en), 
	.data(data3), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v3));

endmodule

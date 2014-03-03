module debug(
	input clk,
	input en,
	input [11:0] rasterX,
	input [11:0] rasterY,
	input [DATA0_WIDTH-1:0] data0,
	input [DATA1_WIDTH-1:0] data1,
	input [DATA2_WIDTH-1:0] data2,
	input [DATA3_WIDTH-1:0] data3,
	input [DATA4_WIDTH-1:0] data4,
	input [DATA5_WIDTH-1:0] data5,
	input [DATA6_WIDTH-1:0] data6,
	input [DATA7_WIDTH-1:0] data7,
	output videoOut);
	
parameter DATA0_WIDTH = 8; parameter DATA0_X = 0; parameter DATA0_Y = 0;
parameter DATA1_WIDTH = 8; parameter DATA1_X = 0; parameter DATA1_Y = 0;
parameter DATA2_WIDTH = 8; parameter DATA2_X = 0; parameter DATA2_Y = 0;
parameter DATA3_WIDTH = 8; parameter DATA3_X = 0; parameter DATA3_Y = 0;
parameter DATA4_WIDTH = 8; parameter DATA4_X = 0; parameter DATA4_Y = 0;
parameter DATA5_WIDTH = 8; parameter DATA5_X = 0; parameter DATA5_Y = 0;
parameter DATA6_WIDTH = 8; parameter DATA6_X = 0; parameter DATA6_Y = 0;
parameter DATA7_WIDTH = 8; parameter DATA7_X = 0; parameter DATA7_Y = 0;


wire v0, v1, v2, v3, v4, v5, v6, v7;

assign videoOut = v0 | v1 | v2 | v3 | v4 | v5 | v6 | v7;

defparam _data0.BITS = DATA0_WIDTH;
defparam _data0.XSTART = DATA0_X; 
defparam _data0.YSTART = DATA0_Y;
hex2vid _data0(
	.clk(clk),
	.en(en), 
	.data(data0), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v0));

defparam _data1.BITS = DATA1_WIDTH;
defparam _data1.XSTART = DATA1_X; 
defparam _data1.YSTART = DATA1_Y;
hex2vid _data1(
	.clk(clk),
	.en(en), 
	.data(data1), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v1));

defparam _data2.BITS = DATA2_WIDTH;
defparam _data2.XSTART = DATA2_X; 
defparam _data2.YSTART = DATA2_Y;
hex2vid _data2(
	.clk(clk),
	.en(en), 
	.data(data2), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v2));

defparam _data3.BITS = DATA3_WIDTH;
defparam _data3.XSTART = DATA3_X; 
defparam _data3.YSTART = DATA3_Y;
hex2vid _data3(
	.clk(clk),
	.en(en), 
	.data(data3), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v3));
	
defparam _data4.BITS = DATA4_WIDTH;
defparam _data4.XSTART = DATA4_X; 
defparam _data4.YSTART = DATA4_Y;
hex2vid _data4(
	.clk(clk),
	.en(en), 
	.data(data4), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v4));

defparam _data5.BITS = DATA5_WIDTH;
defparam _data5.XSTART = DATA5_X; 
defparam _data5.YSTART = DATA5_Y;
hex2vid _data5(
	.clk(clk),
	.en(en), 
	.data(data5), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v5));

defparam _data6.BITS = DATA6_WIDTH;
defparam _data6.XSTART = DATA6_X; 
defparam _data6.YSTART = DATA6_Y;
hex2vid _data6(
	.clk(clk),
	.en(en), 
	.data(data6), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v6));

defparam _data7.BITS = DATA7_WIDTH;
defparam _data7.XSTART = DATA7_X; 
defparam _data7.YSTART = DATA7_Y;
hex2vid _data7(
	.clk(clk),
	.en(en), 
	.data(data7), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v7));

endmodule

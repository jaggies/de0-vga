module debug(
	input clk,
	input en,
	input [11:0] rasterX,
	input [11:0] rasterY,
	input [REGISTER_WIDTH-1:0] data0,
	input [REGISTER_WIDTH-1:0] data1,
	input [REGISTER_WIDTH-1:0] data2,
	input [REGISTER_WIDTH-1:0] data3,
	input [REGISTER_WIDTH-1:0] data4,
	input [REGISTER_WIDTH-1:0] data5,
	input [REGISTER_WIDTH-1:0] data6,
	input [REGISTER_WIDTH-1:0] data7,
	output videoOut);

parameter REGISTER_WIDTH = 8;
parameter SPACING = 10;
parameter X = 8;
parameter Y = 8;

localparam DATA0_Y = Y;
localparam DATA1_Y = DATA0_Y + SPACING;
localparam DATA2_Y = DATA1_Y + SPACING;
localparam DATA3_Y = DATA2_Y + SPACING;
localparam DATA4_Y = DATA3_Y + SPACING;
localparam DATA5_Y = DATA4_Y + SPACING;
localparam DATA6_Y = DATA5_Y + SPACING;
localparam DATA7_Y = DATA6_Y + SPACING;

wire v0, v1, v2, v3, v4, v5, v6, v7;

assign videoOut = v0 | v1 | v2 | v3 | v4 | v5 | v6 | v7;

defparam _data0.BITS = REGISTER_WIDTH;
defparam _data0.XSTART = X; 
defparam _data0.YSTART = DATA0_Y;
hex2vid _data0(
	.clk(clk),
	.en(en), 
	.data(data0), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v0));

defparam _data1.BITS = REGISTER_WIDTH;
defparam _data1.XSTART = X; 
defparam _data1.YSTART = DATA1_Y;
hex2vid _data1(
	.clk(clk),
	.en(en), 
	.data(data1), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v1));

defparam _data2.BITS = REGISTER_WIDTH;
defparam _data2.XSTART = X; 
defparam _data2.YSTART = DATA2_Y;
hex2vid _data2(
	.clk(clk),
	.en(en), 
	.data(data2), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v2));

defparam _data3.BITS = REGISTER_WIDTH;
defparam _data3.XSTART = X; 
defparam _data3.YSTART = DATA3_Y;
hex2vid _data3(
	.clk(clk),
	.en(en), 
	.data(data3), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v3));
	
defparam _data4.BITS = REGISTER_WIDTH;
defparam _data4.XSTART = X; 
defparam _data4.YSTART = DATA4_Y;
hex2vid _data4(
	.clk(clk),
	.en(en), 
	.data(data4), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v4));

defparam _data5.BITS = REGISTER_WIDTH;
defparam _data5.XSTART = X; 
defparam _data5.YSTART = DATA5_Y;
hex2vid _data5(
	.clk(clk),
	.en(en), 
	.data(data5), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v5));

defparam _data6.BITS = REGISTER_WIDTH;
defparam _data6.XSTART = X; 
defparam _data6.YSTART = DATA6_Y;
hex2vid _data6(
	.clk(clk),
	.en(en), 
	.data(data6), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v6));

defparam _data7.BITS = REGISTER_WIDTH;
defparam _data7.XSTART = X; 
defparam _data7.YSTART = DATA7_Y;
hex2vid _data7(
	.clk(clk),
	.en(en), 
	.data(data7), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.vout(v7));

endmodule

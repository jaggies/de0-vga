module vgaText(
	input dotclk,
	input cpu_clk,
	input [ADDR_SIZE-1:0] addr,
	inout [WORD_SIZE-1:0] data,
	input cs,
	input we,
	input oe,
	input test,
	input [11:0] rasterX,
	input [11:0] rasterY,
	output videoOut);
parameter ADDR_SIZE = 10;
parameter FONT_HEIGHT = 16;
parameter WORD_SIZE = 8;

reg [ADDR_SIZE-1:0] textAddr;
reg [WORD_SIZE-1:0] ram [0 : 1<<ADDR_SIZE];
reg [WORD_SIZE-1:0] char;

always @ (rasterX or rasterY) begin
	textAddr = {rasterY[8:4], rasterX[7:3]};
end

assign data = (cs && oe) ? ram[addr] : {WORD_SIZE{1'bz}};

always @ (posedge dotclk) begin
	case (test)
		1'b0: char <= ram[textAddr];
		1'b1: char <= {rasterY[7:4], rasterX[6:3]};
	endcase
end

font8x16 text(
	.clk(dotclk), 
	.char(char), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.fontBit(videoOut)
	);

always @ (posedge cpu_clk) begin
	if (cs && we) begin
		ram[addr] <= data;
	end
end

endmodule

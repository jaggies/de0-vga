module font16x16(
	input clk,
	input [7:0] char,
	input wire [3:0] rasterX,
	input wire [3:0] rasterY,
	output reg fontBit);

reg [3:0] x1,x2;
reg [15:0] q1;
reg [15:0] rom [0:4095] /* synthesis ram_init_file = "vga/font16x16.mif" */;

wire [11:0] char_addr = {char[7:4], rasterY, char[3:0]};

always @ (posedge clk) begin
	x1 <= rasterX;
	x2 <= x1;
	// Swizzle bits since font is stored in little-endian format.
	{q1[7:0],q1[15:8]} <= rom[char_addr];
	fontBit <= ~q1[~x2];
end

endmodule

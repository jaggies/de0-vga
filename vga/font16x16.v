module font16x16(
	input clk,
	input [7:0] char,
	input wire [3:0] rasterX,
	input wire [3:0] rasterY,
	output reg fontBit);

reg [11:0] addr;
reg [3:0] x1, x2;
reg [15:0] q1, q2;
reg [7:0] ch1, ch2;
reg [15:0] rom [0:4095] /* synthesis ram_init_file = "vga/font16x16.mif" */;

always @ (rasterY or ch2) begin
	addr <= {ch2[7:4], rasterY, ch2[3:0]};
end

always @ (posedge clk) begin
	x1 <= rasterX;
	x2 <= x1;
	q1 <= rom[addr];
	q2 <= q1;
	ch1 <= char;
	ch2 <= ch1;
	fontBit <= ~q2[~(x2) - 1];
end

endmodule

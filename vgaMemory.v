module vgaMemory(
	input reset,
	input dotclk,

	// CPU interface
	input cpu_clk,
	input cpu_we,
	input cpu_oe,
	input [ADDR_SIZE-1:0] cpu_addr,
	inout [WORD_SIZE-1:0] cpu_data,

	// SDRAM interface
	input wire sd_clk,
	inout wire [15:0] sd_data,
	output wire [12:0] sd_addr,
	output wire [1:0] sd_dqm,
	output wire [1:0] sd_ba,
	output wire sd_cs,
	output wire sd_we,
	output wire sd_ras,
	output wire sd_cas,

	// Video interface
	input [11:0] rasterX,
	input [11:0] rasterY,
	input visible,
	input newFrame,
	output reg [COLOR_DEPTH-1:0] red,
	output reg [COLOR_DEPTH-1:0] grn,
	output reg [COLOR_DEPTH-1:0] blu
	);
parameter ADDR_SIZE = 24;
parameter WORD_SIZE = 16;
parameter COLOR_DEPTH = 8;

parameter FRAME_BASE = 24'h00000000;
localparam FRAME_END = FRAME_BASE + 8192*1024;

parameter LUT_BASE = FRAME_END;
localparam LUT_END = LUT_BASE + 256;

wire cs_lut;
wire cs_ram;
reg [31:0] ram [255:0];
reg [23:0] lut [255:0];
reg [23:0] videoAddr = 0;

assign cs_ram = cpu_addr >= FRAME_BASE && cpu_addr < FRAME_END;
assign cs_lut = cpu_addr >= LUT_BASE && cpu_addr < LUT_END;

// For testing...
always @ (posedge cpu_clk) begin
//	if (cs_ram && cpu_we) begin
//		if (cpu_addr[1] == 1'b0)
//			ram[cpu_addr[9:1]][15:0] <= cpu_data;
//		else
//			ram[cpu_addr[9:1]][31:16] <= cpu_data;
//	end else if (cs_lut && cpu_we) begin
//		if (cpu_addr[1] == 1'b0)
//			lut[cpu_addr[8:1]][15:0] <= cpu_data;
//		else
//			lut[cpu_addr[8:1]][23:16] <= cpu_data[7:0];
//	end
end

reg [63:0] data;
sdram sd(
	.reset(reset),
	.cpu_clk(cpu_clk),
	.cpu_we(cpu_we),
	.cpu_oe(cpu_oe),
	.cpu_addr(cpu_addr),
	//.cpu_dout(data),
	.sd_clk(sd_clk),
	.cpu_din(sd_data),
	.sd_addr(sd_addr),
	.sd_dqm(sd_dqm),
	.sd_ba(sd_ba),
	.sd_cs(sd_cs),
	.sd_we(sd_we),
	.sd_ras(sd_ras),
	.sd_cas(sd_cas)
);

always @ (posedge dotclk) begin
	if (newFrame) 
		videoAddr <= 24'b0;
	else if (visible)
		videoAddr <= videoAddr + 24'b1;
end

assign cpu_data = cpu_oe ? {WORD_SIZE{1'b0}} : {WORD_SIZE{1'bz}};

reg [31:0] pixelData;
reg [7:0] pixelIndex;

always @ (posedge dotclk) begin
//	red <= ram[videoAddr[12:0]][31:24];
//	grn <= ram[videoAddr[12:0]][23:16];
//	blu <= ram[videoAddr[12:0]][7:0];
	pixelData = ram[videoAddr[10:2]];
	case (videoAddr[1:0])
		2'd3: pixelIndex = pixelData[31:24];
		2'd2: pixelIndex = pixelData[23:16];
		2'd1: pixelIndex = pixelData[15:8];
		2'd0: pixelIndex = pixelData[7:0];
	endcase
	red <= lut[pixelIndex][23:16];
	grn <= lut[pixelIndex][15:8];
	blu <= lut[pixelIndex][7:0];
//	red <= ram[rasterX][23:16];
//	grn <= ram[rasterX][15:0];
//	blu <= ram[rasterX][7:0];
//	red <= rasterX[COLOR_DEPTH-1:0] ^ rasterY[COLOR_DEPTH-1:0];
//	grn <= red ^ rasterX[11:4];
//	blu <= blu ^ grn;
end

// simple init
//reg [7:0] init = 8'hff;
//
//always @ (posedge cpu_clk) begin
//	if (init != 0) begin
//		ram[init][23:16] <= init;
//		ram[init][15:0] <= init;
//		ram[init][7:0] <= init;
//		init <= init - 8'd1;
//	end
//end

endmodule

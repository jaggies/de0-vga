module VideoMux(
	// CPU interface (for LUT)
	input cpuClk,
	input cs_lut,
	input [31:0] cpuAddr,
	input [31:0] cpuDataIn,
	output [31:0] cpuDataOut,
	input cpuRead,
	input cpuWrite,

	// Video interface
	input dotclk,
	input [1:0] overlay,
	input [31:0] videoAddr,
	input [31:0] videoData,
	output wire [7:0] red,
	output wire [7:0] green,
	output wire [7:0] blue,
	output wire [7:0] alpha,

	// Address increment for video pointer
	output wire [3:0] videoAddrIncr
);
`include "vga_defs.v"
parameter MODE = MODE_RGB332;

reg [7:0] redOut, grnOut, bluOut, alphaOut;

assign red = overlay ? lutRed : redOut;
assign green = overlay ? lutGrn : grnOut;
assign blue = overlay ? lutBlu : bluOut;
assign alpha = overlay ? 8'hff : alphaOut;

// Index for palettized video
reg [7:0] index8;
reg [15:0] index16;
wire [7:0] lutRed, lutGrn, lutBlu;

// TODO: separate RGBA channels in LUT so we can pass either
// real RGBA8888 values {r,g,b} (a gamma table) or the same index {i, i, i, i}.
// This will result in consistent latency for both indexed and rgb color.
lut256 lut(
	.cpuClk(cpuClk),
	.en(cs_lut),
	.cpuAddr(cpuAddr[7:0]),
	.cpuDataIn(cpuDataIn),
	.cpuDataOut(cpuDataOut),
	.cpuRead(cpuRead),
	.cpuWrite(cpuWrite),
	.dotclk(dotclk),
	.index(index8),
	.overlay(overlay),
	.red(lutRed),
	.grn(lutGrn),
	.blu(lutBlu)
);

assign videoAddrIncr = increment(MODE);

function [3:0] increment(input [3:0] mode);
	case (mode)
		MODE_LUT8, MODE_RGB332, MODE_GRAY8: increment = 4'd1;
		MODE_ARGB4444, MODE_ARGB1555, MODE_RGB565: increment = 4'd2;
		MODE_ARGB8888: increment = 4'd4;
	endcase
endfunction

function [7:0] demux8(input [1:0] addr, input [31:0] data);
	case (addr)
		2'h0: demux8 = data[31:24];
		2'h1: demux8 = data[23:16];
		2'h2: demux8 = data[15:8];
		2'h3: demux8 = data[7:0];
	endcase
endfunction

function [15:0] demux16(input addr, input [31:0] data);
	case (addr)
		1'h0: demux16 = data[31:16];
		1'h1: demux16 = data[15:0];
	endcase
endfunction

// Cacheline to direct RGBA demux
always @ (posedge dotclk) begin
	index8 <= demux8(videoAddr[1:0], videoData);
	index16 <= demux16(videoAddr[1], videoData);
	case (MODE)
		MODE_LUT8: begin // latency = 3
			redOut <= lutRed;
			grnOut <= lutGrn;
			bluOut <= lutBlu;
			alphaOut <= 8'hff;
		end

		MODE_GRAY8: begin // latency = 2
			redOut <= index8;
			grnOut <= index8;
			bluOut <= index8;
			alphaOut <= 8'hff;
		end

		MODE_RGB332: begin // latency = 2
			redOut <= {index8[7:5], 5'b0};
			grnOut <= {index8[4:2], 5'b0};
			bluOut <= {index8[1:0], 6'b0};
			alphaOut <= 8'hff;
		end

		MODE_ARGB4444: begin // latency = 2
			alphaOut <= {index16[15:12], 4'b0};
			redOut <= {index16[11:8], 4'b0};
			grnOut <= {index16[7:4], 4'b0};
			bluOut <= {index16[3:0], 4'b0};
		end

		MODE_ARGB1555: begin // latency = 2
			alphaOut <= {8{index16[15]}};
			redOut <= {index16[14:10], 3'b0};
			grnOut <= {index16[9:5], 3'b0};
			bluOut <= {index16[4:0], 3'b0};
		end

		MODE_RGB565: begin // latency = 2
			alphaOut <= 8'hff;
			redOut <= {index16[15:11], 3'b0};
			grnOut <= {index16[10:5], 2'b0};
			bluOut <= {index16[4:0], 3'b0};
		end

		MODE_ARGB8888: begin
			alphaOut <= videoData[31:24];
			redOut <= videoData[23:16];
			grnOut <= videoData[15:8];
			bluOut <= videoData[7:0];
		end

		default: begin
			alphaOut <= 8'hff;
			redOut <= 8'h80;
			grnOut <= 8'h80;
			bluOut <= 8'h80;
		end

	endcase
end

endmodule

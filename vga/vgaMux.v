module video_mux(
	// CPU interface (for LUT)
	input cpuClk,
	input cpuEn,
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
	output reg [7:0] red,
	output reg [7:0] green,
	output reg [7:0] blue,
	output reg [7:0] alpha
);
`include "vga_defs.v"
parameter MODE = MODE_LUT8;

// Index for palettized video
reg [7:0] index;
wire [7:0] lutRed, lutGrn, lutBlu;

// TODO: separate RGBA channels in LUT so we can pass either
// real RGBA8888 values {r,g,b} (a gamma table) or the same index {i, i, i, i}.
// This will result in consistent latency for both indexed and rgb color.
lut256(
	.cpuClk(cpuClk),
	.en(cpuEn),
	.cpuAddr(cpuAddr[7:0]),
	.cpuDataIn(cpuDataIn),
	.cpuDataOut(cpuDataOut),
	.cpuRead(cpuRead),
	.cpuWrite(cpuWrite),
	.dotclk(dotclk),
	.index(index),
	.overlay(textOverlay ? 2'd3 : overlay),
	.red(lutRed),
	.grn(lutGrn),
	.blu(lutBlu)
);

// Cacheline to direct RGBA demux
always @ (posedge dotclk) begin
	case (MODE)
		MODE_LUT8: begin
			case (videoAddr[1:0])
				4'h0: index <= videoData[31:24];
				4'h1: index <= videoData[23:16];
				4'h2: index <= videoData[15:8];
				4'h3: index <= videoData[7:0];
			endcase
			red <= lutRed;
			green <= lutGrn;
			blue <= lutBlu;
			alpha <= 8'd0;
		end

		MODE_ARGB4444: begin
			case (videoAddr[1])
				1'b0: begin
					alpha <= {videoData[31:28], videoData[31:28]};
					red <= {videoData[27:24], videoData[27:24]};
					green <= {videoData[23:20], videoData[23:20]};
					blue <= {videoData[19:16], videoData[19:16]};
				end
				1'b1: begin
					alpha <= {videoData[15:12], videoData[15:12]};
					red <= {videoData[11:8], videoData[11:8]};
					green <= {videoData[7:4], videoData[7:4]};
					blue <= {videoData[3:0], videoData[3:0]};
				end
			endcase
		end

		MODE_ARGB1555: begin
			case (videoAddr[1])
				1'b0: begin
					alpha <= {8{videoData[31]}};
					red <= {videoData[30:26], videoData[28:26]};
					green <= {videoData[25:21], videoData[23:21]};
					blue <= {videoData[20:16], videoData[18:16]};
				end
				1'b1: begin
					alpha <= {8{videoData[15]}};
					red <= {videoData[14:10], videoData[12:10]};
					green <= {videoData[9:5], videoData[7:5]};
					blue <= {videoData[4:0], videoData[2:0]};
				end
			endcase
		end

		MODE_ARGB8888: begin
			alpha <= videoData[31:24];
			red <= videoData[23:16];
			green <= videoData[15:8];
			blue <= videoData[7:0];
		end

		default: begin
			alpha <= 8'd00;
			red <= 8'd80;
			green <= 8'd80;
			blue <= 8'd80;
		end

	endcase
end

endmodule

module video_mux(reset, dotclk,
	cpu_clk, cpu_addr, cpu_data, cpu_we, cpu_oe,
	sd_clk, sd_data, sd_addr, sd_dqm, sd_ba, sd_cs, sd_we, sd_ras, sd_cas,
	rasterX, rasterY, red, green, blue, alpha);
localparam MODE_LUT8 = 0;
localparam MODE_ARGB4444 = 1;
localparam MODE_ARGB1555 = 2;
localparam MODE_ARGB8888 = 3;
localparam RED_LUT_BASE = 12'h000;
localparam GRN_LUT_BASE = 12'h100;
localparam BLU_LUT_BASE = 12'h200;
parameter MODE = MODE_LUT8;

// CPU interface
input reset;
input cpu_clk;
input cpu_we;
input cpu_oe;
input [11:0] cpu_addr;
input [15:0] cpu_data;

// Video interface
input dotclk;
input [11:0] rasterX;
input [11:0] rasterY;
output reg [7:0] red;
output reg [7:0] green;
output reg [7:0] blue;
output reg [7:0] alpha;

// SDRAM interface
input wire sd_clk;
inout wire [15:0] sd_data;
output wire [12:0] sd_addr;
output wire [1:0] sd_dqm;
output wire [1:0] sd_ba;
output wire sd_cs;
output wire sd_we;
output wire sd_ras;
output wire sd_cas;

// Storage
reg [7:0] lutAddr;
reg [7:0] ram[767:0];

// RAM state
reg [23:0] ramPointer;
reg [63:0] cacheLine;
reg [1:0] ds = 2'b0; // data select
reg oe;
reg we;

// Instantiate SDRAM controller
sdram sdRam(
	.sd_clk(sd_clk),
	.sd_data(sd_data),
	.sd_addr(sd_addr),
	.sd_dqm(sd_dqm),
	.sd_ba(sd_ba),
	.sd_cs(sd_cs),
	.sd_we(sd_we),
	.sd_ras(sd_ras),
	.sd_cas(sd_cas),
	.cpu_init(reset),
	.cpu_clk(cpu_clk),
	.cpu_din(cpu_data),
	.cpu_dout(cacheLine),
	.cpu_addr(ramPointer),
	.cpu_ds(ds),
	.cpu_oe(oe),
	.cpu_we(we)
);

// Write to configuration registers (LUT)
always @ (posedge cpu_clk) begin
	if (cpu_we) ram[cpu_addr] <= cpu_data[7:0];
end

// Cacheline to LUT addr demux
always @ (rasterX or cacheLine) begin
   if (MODE == MODE_LUT8) begin
		case (rasterX[2:0])
			4'h0: lutAddr <= cacheLine[63:56];
			4'h1: lutAddr <= cacheLine[55:48];
			4'h2: lutAddr <= cacheLine[47:40];
			4'h3: lutAddr <= cacheLine[39:32];
			4'h4: lutAddr <= cacheLine[31:24];
			4'h5: lutAddr <= cacheLine[23:16];
			4'h6: lutAddr <= cacheLine[15:8];
			4'h7: lutAddr <= cacheLine[7:0];
		endcase
	end
end

// Cacheline to direct RGBA demux
always @ (posedge dotclk) begin
	case (MODE)
		MODE_LUT8: begin
			red <= ram[RED_LUT_BASE | lutAddr];
			green <= ram[GRN_LUT_BASE | lutAddr];
			blue <= ram[BLU_LUT_BASE | lutAddr];
			alpha <= 8'd0;
		end
		
		MODE_ARGB4444: begin
			case (rasterX[1:0])
				2'd0: begin
					alpha <= {cacheLine[63:60], cacheLine[63:60]};
					red <= {cacheLine[59:56], cacheLine[59:56]};
					green <= {cacheLine[55:52], cacheLine[55:52]};
					blue <= {cacheLine[51:48], cacheLine[51:48]};
				end
				2'd1: begin
					alpha <= {cacheLine[47:44], cacheLine[47:44]};
					red <= {cacheLine[43:40], cacheLine[43:40]};
					green <= {cacheLine[39:36], cacheLine[39:36]};
					blue <= {cacheLine[35:32], cacheLine[35:32]};
				end
				2'd2: begin
					alpha <= {cacheLine[31:28], cacheLine[31:28]};
					red <= {cacheLine[27:24], cacheLine[27:24]};
					green <= {cacheLine[23:20], cacheLine[23:20]};
					blue <= {cacheLine[19:16], cacheLine[19:16]};
				end
				2'd3: begin
					alpha <= {cacheLine[15:12], cacheLine[15:12]};
					red <= {cacheLine[11:8], cacheLine[11:8]};
					green <= {cacheLine[7:4], cacheLine[7:4]};
					blue <= {cacheLine[3:0], cacheLine[3:0]};
				end
			endcase
		end
		
		MODE_ARGB1555: begin
			case (rasterX[1:0])
				2'd0: begin
					// alpha <= 8{cacheLine[63]};
					red <= {cacheLine[62:58], cacheLine[60:58]};
					green <= {cacheLine[57:53], cacheLine[55:53]};
					blue <= {cacheLine[52:48], cacheLine[50:48]};
				end
				2'd1: begin
					// alpha <= 8{cacheLine[47]};
					red <= {cacheLine[46:42], cacheLine[44:42]};
					green <= {cacheLine[41:37], cacheLine[39:37]};
					blue <= {cacheLine[36:32], cacheLine[34:32]};
				end
				2'd2: begin
					// alpha <= 8{cacheLine[31]};
					red <= {cacheLine[30:26], cacheLine[28:26]};
					green <= {cacheLine[25:21], cacheLine[23:21]};
					blue <= {cacheLine[20:16], cacheLine[18:16]};
				end
				2'd3: begin
					// alpha <= 8{cacheLine[15]};
					red <= {cacheLine[14:10], cacheLine[12:10]};
					green <= {cacheLine[9:5], cacheLine[7:5]};
					blue <= {cacheLine[4:0], cacheLine[2:0]};
				end
			endcase
		end
		
		MODE_ARGB8888: begin
			case (rasterX[0])
				1'd0: begin
					alpha <= cacheLine[63:56];
					red <= cacheLine[55:48];
					green <= cacheLine[47:40];
					blue <= cacheLine[39:32];
				end
				1'd1: begin
					alpha <= cacheLine[31:24];
					red <= cacheLine[23:16];
					green <= cacheLine[15:8];
					blue <= cacheLine[7:0];
				end
			endcase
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

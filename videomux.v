module video_mux(clk, rasterX, rasterY, ramData, red, green, blue, alpha);
localparam MODE_LUT8 = 0;
localparam MODE_ARGB4444 = 1;
localparam MODE_ARGB1555 = 2;
localparam MODE_ARGB8888 = 3;
parameter MODE = MODE_LUT8;
input clk;
input [11:0] rasterX;
input [11:0] rasterY;
input [63:0] ramData;
output reg [7:0] red;
output reg [7:0] green;
output reg [7:0] blue;
output reg [7:0] alpha;

reg [7:0] lut_addr;

always @ (rasterX or ramData) begin
   if (MODE == MODE_LUT8) begin
		case (rasterX[2:0])
			4'h0: lut_addr <= ramData[63:56];
			4'h1: lut_addr <= ramData[55:48];
			4'h2: lut_addr <= ramData[47:40];
			4'h3: lut_addr <= ramData[39:32];
			4'h4: lut_addr <= ramData[31:24];
			4'h5: lut_addr <= ramData[23:16];
			4'h6: lut_addr <= ramData[15:8];
			4'h7: lut_addr <= ramData[7:0];
		endcase
	end
end

always @ (posedge clk) begin
	case (MODE)
		MODE_LUT8: begin
			red <= lut_addr; // TODO: actually use LUT
			green <= lut_addr;
			blue <= lut_addr;
			alpha <= 8'd0;
		end
		
		MODE_ARGB4444: begin
			case (rasterX[1:0])
				2'd0: begin
					alpha <= {ramData[63:60], ramData[63:60]};
					red <= {ramData[59:56], ramData[59:56]};
					green <= {ramData[55:52], ramData[55:52]};
					blue <= {ramData[51:48], ramData[51:48]};
				end
				2'd1: begin
					alpha <= {ramData[47:44], ramData[47:44]};
					red <= {ramData[43:40], ramData[43:40]};
					green <= {ramData[39:36], ramData[39:36]};
					blue <= {ramData[35:32], ramData[35:32]};
				end
				2'd2: begin
					alpha <= {ramData[31:28], ramData[31:28]};
					red <= {ramData[27:24], ramData[27:24]};
					green <= {ramData[23:20], ramData[23:20]};
					blue <= {ramData[19:16], ramData[19:16]};
				end
				2'd3: begin
					alpha <= {ramData[15:12], ramData[15:12]};
					red <= {ramData[11:8], ramData[11:8]};
					green <= {ramData[7:4], ramData[7:4]};
					blue <= {ramData[3:0], ramData[3:0]};
				end
			endcase
		end
		
		MODE_ARGB1555: begin
			case (rasterX[1:0])
				2'd0: begin
					// alpha <= 8{ramData[63]};
					red <= {ramData[62:58], ramData[60:58]};
					green <= {ramData[57:53], ramData[55:53]};
					blue <= {ramData[52:48], ramData[50:48]};
				end
				2'd1: begin
					// alpha <= 8{ramData[47]};
					red <= {ramData[46:42], ramData[44:42]};
					green <= {ramData[41:37], ramData[39:37]};
					blue <= {ramData[36:32], ramData[34:32]};
				end
				2'd2: begin
					// alpha <= 8{ramData[31]};
					red <= {ramData[30:26], ramData[28:26]};
					green <= {ramData[25:21], ramData[23:21]};
					blue <= {ramData[20:16], ramData[18:16]};
				end
				2'd3: begin
					// alpha <= 8{ramData[15]};
					red <= {ramData[14:10], ramData[12:10]};
					green <= {ramData[9:5], ramData[7:5]};
					blue <= {ramData[4:0], ramData[2:0]};
				end
			endcase
		end
		
		MODE_ARGB8888: begin
			case (rasterX[0])
				1'd0: begin
					alpha <= ramData[63:56];
					red <= ramData[55:48];
					green <= ramData[47:40];
					blue <= ramData[39:32];
				end
				1'd1: begin
					alpha <= ramData[31:24];
					red <= ramData[23:16];
					green <= ramData[15:8];
					blue <= ramData[7:0];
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

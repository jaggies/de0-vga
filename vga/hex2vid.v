// Display a 32-bit integer on the screen at position (XPOS, YPOS)
module hex2vid(
	input clk,
	input en,
	input [BITS-1:0] data,
	input [11:0] rasterX,
	input [11:0] rasterY,
	output reg vout);

	parameter BITS = 32;
	parameter [11:0] XSTART = 12'd0; 
	parameter [11:0] YSTART = 12'd0;

	localparam FONTWIDTH = 8;
	localparam FONTHEIGHT = 8;

	reg visible;
	reg [7:0] fontLine;
	reg [3:0] fontData;
	reg signed [12:0] xpos;
	reg signed [12:0] ypos;
	reg [6:0] addr;
	reg [12:0] xdelayed;

	always @ (rasterX or rasterY or data or en) begin
		xpos = rasterX - XSTART;
		ypos = rasterY - YSTART;
		case (xpos[5:3])
			4'h0: fontData = data[31:28];
			4'h1: fontData = data[27:24];
			4'h2: fontData = data[23:20];
			4'h3: fontData = data[19:16];
			4'h4: fontData = data[15:12];
			4'h5: fontData = data[11:8];
			4'h6: fontData = data[7:4];
			4'h7: fontData = data[3:0];
		endcase
		addr = {fontData[3:0], ypos[2:0]};
		visible = en && (rasterX >= XSTART && rasterY >= YSTART 
				&& (rasterX < (XSTART + (BITS>>2) * FONTWIDTH)) 
				&& (rasterY < (YSTART + FONTHEIGHT))
				);
	end
	
	always @ (posedge clk) begin
		xdelayed <= xpos;
		vout <= visible ? fontLine[~xdelayed[2:0]] : 1'b0;
	end
	
	always @(posedge clk) begin
		case (addr)
			// Stored top-to-bottom, left-to-right
			7'h00: fontLine <= 8'b00000000;
			7'h01: fontLine <= 8'b00111000;
			7'h02: fontLine <= 8'b11000110;
			7'h03: fontLine <= 8'b11000110;
			7'h04: fontLine <= 8'b11000110;
			7'h05: fontLine <= 8'b11000110;
			7'h06: fontLine <= 8'b11000110;
			7'h07: fontLine <= 8'b00111000;
			
			7'h08: fontLine <= 8'b00000000;
			7'h09: fontLine <= 8'b00011000;
			7'h0a: fontLine <= 8'b00111000;
			7'h0b: fontLine <= 8'b01111000;
			7'h0c: fontLine <= 8'b00011000;
			7'h0d: fontLine <= 8'b00011000;
			7'h0e: fontLine <= 8'b00011000;
			7'h0f: fontLine <= 8'b01111110;
			
			7'h10: fontLine <= 8'b00000000;
			7'h11: fontLine <= 8'b01111100;
			7'h12: fontLine <= 8'b11000110;
			7'h13: fontLine <= 8'b00001100;
			7'h14: fontLine <= 8'b00011000;
			7'h15: fontLine <= 8'b00110000;
			7'h16: fontLine <= 8'b01100000;
			7'h17: fontLine <= 8'b11111110;
			
			7'h18: fontLine <= 8'b00000000;
			7'h19: fontLine <= 8'b01111110;
			7'h1a: fontLine <= 8'b00000110;
			7'h1b: fontLine <= 8'b00011000;
			7'h1c: fontLine <= 8'b00111100;
			7'h1d: fontLine <= 8'b00000110;
			7'h1e: fontLine <= 8'b11000110;
			7'h1f: fontLine <= 8'b01111100;
			
			7'h20: fontLine <= 8'b00000000;
			7'h21: fontLine <= 8'b00001100;
			7'h22: fontLine <= 8'b00011100;
			7'h23: fontLine <= 8'b01101100;
			7'h24: fontLine <= 8'b11111110;
			7'h25: fontLine <= 8'b00001100;
			7'h26: fontLine <= 8'b00001100;
			7'h27: fontLine <= 8'b00001100;
			
			7'h28: fontLine <= 8'b00000000;
			7'h29: fontLine <= 8'b11111110;
			7'h2a: fontLine <= 8'b11000000;
			7'h2b: fontLine <= 8'b11000000;
			7'h2c: fontLine <= 8'b11111100;
			7'h2d: fontLine <= 8'b00000110;
			7'h2e: fontLine <= 8'b11000110;
			7'h2f: fontLine <= 8'b01111100;
			
			7'h30: fontLine <= 8'b00000000;
			7'h31: fontLine <= 8'b01111100;
			7'h32: fontLine <= 8'b11000110;
			7'h33: fontLine <= 8'b11000000;
			7'h34: fontLine <= 8'b11111100;
			7'h35: fontLine <= 8'b11000110;
			7'h36: fontLine <= 8'b11000110;
			7'h37: fontLine <= 8'b00111000;
			
			7'h38: fontLine <= 8'b00000000;
			7'h39: fontLine <= 8'b11111110;
			7'h3a: fontLine <= 8'b00001100;
			7'h3b: fontLine <= 8'b00011000;
			7'h3c: fontLine <= 8'b00110000;
			7'h3d: fontLine <= 8'b01100000;
			7'h3e: fontLine <= 8'b11000000;
			7'h3f: fontLine <= 8'b11000000;
			
			7'h40: fontLine <= 8'b00000000;
			7'h41: fontLine <= 8'b01111100;
			7'h42: fontLine <= 8'b11000110;
			7'h43: fontLine <= 8'b11000110;
			7'h44: fontLine <= 8'b01111100;
			7'h45: fontLine <= 8'b11000110;
			7'h46: fontLine <= 8'b11000110;
			7'h47: fontLine <= 8'b01111100;
			
			7'h48: fontLine <= 8'b00000000;
			7'h49: fontLine <= 8'b01111100;
			7'h4a: fontLine <= 8'b11000110;
			7'h4b: fontLine <= 8'b11000110;
			7'h4c: fontLine <= 8'b01111110;
			7'h4d: fontLine <= 8'b00000110;
			7'h4e: fontLine <= 8'b00000110;
			7'h4f: fontLine <= 8'b01111100;
			
			7'h50: fontLine <= 8'b00000000;
			7'h51: fontLine <= 8'b00111000;
			7'h52: fontLine <= 8'b01101100;
			7'h53: fontLine <= 8'b11000110;
			7'h54: fontLine <= 8'b11111110;
			7'h55: fontLine <= 8'b11000110;
			7'h56: fontLine <= 8'b11000110;
			7'h57: fontLine <= 8'b11000110;
			
			7'h58: fontLine <= 8'b00000000;
			7'h59: fontLine <= 8'b11111000;
			7'h5a: fontLine <= 8'b01100110;
			7'h5b: fontLine <= 8'b01100110;
			7'h5c: fontLine <= 8'b01111000;
			7'h5d: fontLine <= 8'b01100110;
			7'h5e: fontLine <= 8'b01100110;
			7'h5f: fontLine <= 8'b11111100;
			
			7'h60: fontLine <= 8'b00000000;
			7'h61: fontLine <= 8'b01111100;
			7'h62: fontLine <= 8'b11000110;
			7'h63: fontLine <= 8'b11000000;
			7'h64: fontLine <= 8'b11000000;
			7'h65: fontLine <= 8'b11000000;
			7'h66: fontLine <= 8'b11000110;
			7'h67: fontLine <= 8'b01111100;
			
			7'h68: fontLine <= 8'b00000000;
			7'h69: fontLine <= 8'b11111100;
			7'h6a: fontLine <= 8'b01100110;
			7'h6b: fontLine <= 8'b01100110;
			7'h6c: fontLine <= 8'b01100110;
			7'h6d: fontLine <= 8'b01100110;
			7'h6e: fontLine <= 8'b01100110;
			7'h6f: fontLine <= 8'b11111100;
			
			7'h70: fontLine <= 8'b00000000;
			7'h71: fontLine <= 8'b11111110;
			7'h72: fontLine <= 8'b11000000;
			7'h73: fontLine <= 8'b11000000;
			7'h74: fontLine <= 8'b11111000;
			7'h75: fontLine <= 8'b11000000;
			7'h76: fontLine <= 8'b11000000;
			7'h77: fontLine <= 8'b11111110;
			
			7'h78: fontLine <= 8'b00000000;
			7'h79: fontLine <= 8'b11111110;
			7'h7a: fontLine <= 8'b11000000;
			7'h7b: fontLine <= 8'b11000000;
			7'h7c: fontLine <= 8'b11111100;
			7'h7d: fontLine <= 8'b11000000;
			7'h7e: fontLine <= 8'b11000000;
			7'h7f: fontLine <= 8'b11000000;
		endcase
	end
endmodule 



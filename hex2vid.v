// Display a 64-bit integer on the screen at position (XPOS, YPOS)
// TODO: use character positions instead of absolute pixels?
module hex2vid(en, data, rasterX, rasterY, vout);
   parameter BITS = 64;
   parameter XSTART = 0; 
	parameter YSTART = 0;
	localparam FONTWIDTH = 8;
	localparam FONTHEIGHT = 8;
	input en; // enable
	input [BITS-1:0] data;
	input [11:0] rasterX;
	input [11:0] rasterY;
	output vout;
	wire vout;
	reg [3:0] nibble;
	reg invisible;
	wire vtmp;
	reg [11:0] realX;
	reg [11:0] realY;
	reg [63:0] storage = 64'd0;
	
	assign vout = invisible ? 1'b0 : vtmp && en;
	
	always @ (rasterX or rasterY) begin
	   invisible <= ( 
		   (rasterX < XSTART) 
			|| (rasterX >= (XSTART + (BITS>>2)*FONTWIDTH))
			|| (rasterY < YSTART) 
			|| (rasterY >= (YSTART + FONTHEIGHT))
			);
		realX <= rasterX - XSTART;
		realY <= rasterY - YSTART;
	end
	
	always @ (data) begin
	   // left-justify data for display
		storage[63:64-BITS] = data;
	end
	
	always @ (storage or realX) begin
		case (realX[6:3])
				4'h0: nibble <= storage[63:60];
				4'h1: nibble <= storage[59:56];
				4'h2: nibble <= storage[55:52];
				4'h3: nibble <= storage[51:48];
				4'h4: nibble <= storage[47:44];
				4'h5: nibble <= storage[43:40];
				4'h6: nibble <= storage[39:36];
				4'h7: nibble <= storage[35:32];
				4'h8: nibble <= storage[31:28];
				4'h9: nibble <= storage[27:24];
				4'ha: nibble <= storage[23:20];
				4'hb: nibble <= storage[19:16];
				4'hc: nibble <= storage[15:12];
				4'hd: nibble <= storage[11:8];
				4'he: nibble <= storage[7:4];
				4'hf: nibble <= storage[3:0];
		endcase
	end
	fontbit fbits(
		.nibble(nibble),
		.col(realX[2:0]),
		.row(realY[2:0]),
		.outbit(vtmp));
endmodule

module fontbit(nibble, col, row, outbit);
	input [3:0] nibble;
	input	[2:0] col, row;
	output outbit;
	reg outbit;
	reg [5:0] bitpos;
	reg [63:0] digit;
	always @(nibble or col or row or digit) begin
		// #1 $display("\t\t\t\t\t\t\t\tbitpos=%d %b", bitpos, digit[{(~row), ~col}]);
		outbit <= digit[{~row, ~col}];
	end
	always @(nibble) begin
		$display("Nibble=%x", nibble);
    	case (nibble)
			// Stored top-to-bottom, left-to-right
			4'h0: digit <= 64'b00000000_01110000_10001000_10001000_10001000_10001000_10001000_01110000;
			4'h1: digit <= 64'b00000000_00100000_01100000_10100000_00100000_00100000_00100000_11111000;
			4'h2: digit <= 64'b00000000_01110000_10001000_00001000_00110000_01000000_10000000_11111000;
			4'h3: digit <= 64'b00000000_11111000_00001000_00010000_00110000_00001000_10001000_01110000;
			4'h4: digit <= 64'b00000000_00010000_00110000_01010000_11111000_00010000_00010000_00010000;
			4'h5: digit <= 64'b00000000_11111000_10000000_10110000_11001000_00001000_10001000_01110000;
			4'h6: digit <= 64'b00000000_00110000_01000000_10000000_10110000_11001000_10001000_01110000;
			4'h7: digit <= 64'b00000000_11111000_00001000_00010000_00010000_00100000_01000000_01000000;
			4'h8: digit <= 64'b00000000_01110000_10001000_10001000_01110000_10001000_10001000_01110000;
			4'h9: digit <= 64'b00000000_01110000_10001000_10011000_01101000_00001000_00010000_01100000;
			4'ha: digit <= 64'b00000000_00100000_01010000_10001000_10001000_11111000_10001000_10001000;
			4'hb: digit <= 64'b00000000_11110000_01001000_01001000_01110000_01001000_01001000_11110000;
			4'hc: digit <= 64'b00000000_01110000_10001000_10000000_10000000_10000000_10001000_01110000;
			4'hd: digit <= 64'b00000000_11110000_01001000_01001000_01001000_01001000_01001000_11110000;
			4'he: digit <= 64'b00000000_11111000_10000000_10000000_11110000_10000000_10000000_11111000;
			4'hf: digit <= 64'b00000000_11111000_10000000_10000000_11110000_10000000_10000000_10000000;
		endcase
	end
endmodule 



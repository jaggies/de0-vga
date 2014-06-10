module vgaTest(clk, testMode, xres, yres, x, y, r, g, b);
parameter COLOR_DEPTH = 1;
parameter [COLOR_DEPTH-1:0] COLOR_BLACK = 0;
parameter [COLOR_DEPTH-1:0] COLOR_WHITE = {COLOR_DEPTH{1'b1}};
parameter [COLOR_DEPTH-1:0] LSB_TEST_HIGH = 32;
parameter [COLOR_DEPTH-1:0] LSB_TEST_LOW =  1;
input clk;
input [3:0] testMode;
input [11:0] xres;
input [11:0] yres;
input [11:0] x;
input [11:0] y;
output wire [COLOR_DEPTH-1:0] r;
output wire [COLOR_DEPTH-1:0] g;
output wire [COLOR_DEPTH-1:0] b;

reg [COLOR_DEPTH-1:0] red, grn, blu;

assign r = red;
assign g = grn;
assign b = blu;

wire [7:0] mandel;
Mandelbrot mand0(clk, x, y, mandel);

always @(posedge clk) begin
	case (testMode)
		4'b0001 : begin // Decreasing grey ramp
			red <= ~x[COLOR_DEPTH:1]; 
			grn <= ~x[COLOR_DEPTH:1]; 
			blu <= ~x[COLOR_DEPTH:1];
		end
		4'b0010 : begin	// Checkerboard fine
			red <= {COLOR_DEPTH{x[0]^y[0]}}; 
			grn <= {COLOR_DEPTH{x[0]^y[0]}}; 
			blu <= {COLOR_DEPTH{x[0]^y[0]}}; 
		end
		4'b0011 : begin	// Checkerboard course
			red <= {COLOR_DEPTH{x[5]^y[5]}}; 
			grn <= {COLOR_DEPTH{x[5]^y[5]}}; 
			blu <= {COLOR_DEPTH{x[5]^y[5]}}; 
		end
		4'b0100 : begin // 2D Color ramp
			red <= x[COLOR_DEPTH:1];
			grn <= y[COLOR_DEPTH:1];
			blu <= y[COLOR_DEPTH+3:4];	
		end
		4'b0101 : begin // Red color ramp
			red <= x[COLOR_DEPTH:1];
			grn <= 0;
			blu <= 0;	
		end
		4'b0110 : begin // Green color ramp
			red <= 0;
			grn <= x[COLOR_DEPTH:1];
			blu <= 0;	
		end
		4'b0111 : begin // Blue color ramp
			red <= 0;
			grn <= 0;
			blu <= x[COLOR_DEPTH:1];	
		end
		4'b1000 : begin // LSB red
			red <= x[5]^y[5] ? LSB_TEST_HIGH : LSB_TEST_LOW;
			grn <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
			blu <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
		end
		4'b1001 : begin // LSB green
			red <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
			grn <= x[5]^y[5] ? LSB_TEST_HIGH : LSB_TEST_LOW;
			blu <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
		end
		4'b1010 : begin // LSB blue
			red <= mandel << 4;
			grn <= mandel << 4;
			blu <= mandel << 4;
		end
//		4'b1010 : begin // LSB blue
//			red <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
//			grn <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
//			blu <= x[5]^y[5] ? LSB_TEST_HIGH : LSB_TEST_LOW;
//		end
		4'b1011 : begin // All white
			red <= COLOR_WHITE;
			grn <= COLOR_WHITE;
			blu <= COLOR_WHITE;
		end
		4'b1100 : begin // Border test
			red <= (x == 0 || y == 0 || x == xres-1 || y == yres-1) ? COLOR_WHITE : COLOR_BLACK;
			grn <= (x == 0 || y == 0 || x == xres-1 || y == yres-1) ? COLOR_WHITE : COLOR_BLACK;
			blu <= (x == 0 || y == 0 || x == xres-1 || y == yres-1) ? COLOR_WHITE : COLOR_BLACK;	
		end
		4'b1101 : begin // 16x16 grid test
			red <= (x[3:0] == 4'b0 || y[3:0] == 4'b0) ? COLOR_WHITE : COLOR_BLACK;
			grn <= COLOR_BLACK;
			blu <= COLOR_BLACK;
		end
		4'b1110 : begin // horizontal lines
			red <= y[0] ? COLOR_WHITE : COLOR_BLACK;
			grn <= y[0] ? COLOR_WHITE : COLOR_BLACK;
			blu <= y[0] ? COLOR_WHITE : COLOR_BLACK;
		end
		4'b1111 : begin // vertical lines
			red <= x[0] ? COLOR_WHITE : COLOR_BLACK;
			grn <= x[0] ? COLOR_WHITE : COLOR_BLACK;
			blu <= x[0] ? COLOR_WHITE : COLOR_BLACK;
		end
		default : begin
			red <= COLOR_BLACK;
			grn <= COLOR_BLACK;
			blu <= COLOR_BLACK;
		end
	endcase
end
endmodule

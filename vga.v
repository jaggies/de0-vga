module vga_block(dotclk, reset, overlay, mode, ired, igrn, iblu, test, x, y, visible, red, grn, blu, hsync, vsync);
	parameter COLOR_DEPTH = 3;
	parameter VGA_MODE = 5;
	parameter [COLOR_DEPTH-1:0] LSB_TEST_HIGH = 32;
	parameter [COLOR_DEPTH-1:0] LSB_TEST_LOW =  1;
	parameter [COLOR_DEPTH-1:0] COLOR_BLACK = 0;

	input dotclk, reset, overlay;
	input [2:0] mode;
	input [COLOR_DEPTH-1:0] ired, igrn, iblu;
	input [3:0] test;
	output [11:0] x, y;
	output visible;
	output [COLOR_DEPTH-1:0] red, grn, blu;
	output hsync;
	output vsync;
	
	// Mirror output values
	wire [11:0] x,y;
	reg  [COLOR_DEPTH-1:0] red, grn, blu;
	wire hsync, vsync;

	reg [COLOR_DEPTH-1:0] _color [2:0];
	wire visible_w;
	reg visible;

	vgaTiming t(
		.dotclk(dotclk), 
		.reset(reset),
		.mode(mode), 
		.x(x), 
		.y(y), 
		.visible(visible_w), 
		.hsync(hsync),
		.vsync(vsync)
		);

	// Observe changes in visibility
	always @(posedge dotclk) begin // visible or _color[0] or _color[1] or _color[2]) begin
		if (visible_w) begin
			red <= _color[0];
			grn <= _color[1];
			blu <= _color[2];
		end else begin
			red <= {COLOR_DEPTH{1'b0}};
			grn <= {COLOR_DEPTH{1'b0}};
			blu <= {COLOR_DEPTH{1'b0}};
		end
		visible <= visible_w;	// delayed version of visible to match pixels
	end

	// Change color when x changes
	always @(posedge dotclk) begin //x or y or overlay) begin
		if (overlay) begin
			_color[0] <= {COLOR_DEPTH{1'b1}};
			_color[1] <= {COLOR_DEPTH{1'b1}};
			_color[2] <= {COLOR_DEPTH{1'b1}};
		end else begin
			case (test)
				4'b0001 : begin
		  				// Decreasing grey ramp
						_color[0] <= ~x[COLOR_DEPTH:1]; 
						_color[1] <= ~x[COLOR_DEPTH:1]; 
						_color[2] <= ~x[COLOR_DEPTH:1];
					end
				4'b0010 : begin	
						// Checkerboard 
						_color[0] <= {COLOR_DEPTH{x[0]^y[0]}}; 
						_color[1] <= {COLOR_DEPTH{x[0]^y[0]}}; 
						_color[2] <= {COLOR_DEPTH{x[0]^y[0]}}; 
					end
				4'b0011 : begin	
						// Checkerboard 
						_color[0] <= {COLOR_DEPTH{x[5]^y[5]}}; 
						_color[1] <= {COLOR_DEPTH{x[5]^y[5]}}; 
						_color[2] <= {COLOR_DEPTH{x[5]^y[5]}}; 
					end
				4'b0100 : begin
						// Color ramp 
						_color[0] <= x[COLOR_DEPTH:1];
						_color[1] <= y[COLOR_DEPTH:1];
						_color[2] <= y[COLOR_DEPTH+3:4];	
					end
				4'b0101 : begin
					// Color ramp 
					_color[0] <= x[COLOR_DEPTH:1];
					_color[1] <= 0;
					_color[2] <= 0;	
				end
				4'b0110 : begin
					// Color ramp 
					_color[0] <= 0;
					_color[1] <= x[COLOR_DEPTH:1];
					_color[2] <= 0;	
				end
				4'b0111 : begin
					// Color ramp 
					_color[0] <= 0;
					_color[1] <= 0;
					_color[2] <= x[COLOR_DEPTH:1];	
				end
				4'b1000 : begin
					// LSB red
					_color[0] <= x[5]^y[5] ? LSB_TEST_HIGH : LSB_TEST_LOW;
					_color[1] <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
					_color[2] <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
				end
				4'b1001 : begin
					// LSB green 
					_color[0] <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
					_color[1] <= x[5]^y[5] ? LSB_TEST_HIGH : LSB_TEST_LOW;
					_color[2] <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
				end
				4'b1010 : begin
					// LSB blue 
					_color[0] <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
					_color[1] <= x[5]^y[5] ? LSB_TEST_HIGH : COLOR_BLACK;
					_color[2] <= x[5]^y[5] ? LSB_TEST_HIGH : LSB_TEST_LOW;
				end
				4'b1011 : begin
					// white 
					_color[0] <= {COLOR_DEPTH{1'b1}};
					_color[1] <= {COLOR_DEPTH{1'b1}};
					_color[2] <= {COLOR_DEPTH{1'b1}};	
				end
				default : 
					begin
						// Input pixel
						_color[0] <= ired;  
						_color[1] <= igrn;  
						_color[2] <= iblu;
					end
			endcase
		end
	end

endmodule

module vgaTable(mode, hpix, hstart, hend, htotal, vpix, vstart, vend, vtotal);
	input [2:0] mode;
	output [11:0] hpix, hstart, hend, htotal, vpix, vstart, vend, vtotal;
	reg [11:0] hpix, hstart, hend, htotal, vpix, vstart, vend, vtotal;

	always @(mode) begin
	case (mode)
	    3'd0: begin
		// 640x480@60Hz 25.2MHz  M=1 N=2
		hpix<=11'd640; hstart<=11'd656; hend<=11'd752; htotal<=11'd800;
		vpix<=11'd480; vstart<=11'd490; vend<=11'd492; vtotal<=11'd525;
	    end

	    3'd1: begin
		// 800x600@60Hz 40.0MHz
		hpix<=12'd800;  hstart<=12'd840;  hend<=12'd968;  htotal<=12'd1056;
		vpix<=12'd600;  vstart<=12'd601;  vend<=12'd605;  vtotal<=12'd628;
	    end
	
	    3'd2: begin
		// 1024x768@60Hz 65 MHz  M=13 N=10
		hpix<=11'd1024; hstart<=11'd1048; hend<=11'd1184; htotal<=11'd1344;
		vpix<=11'd768;  vstart<=11'd771;  vend<=11'd777;  vtotal<=11'd806;
	    end

	    3'd3: begin
		// 1280x1024@60Hz 108.333MHz M=13 N=6
		hpix<=12'd1280; hstart<=12'd1310; hend<=12'd1430; htotal<=12'd1650;
		vpix<=12'd1024; vstart<=12'd1027; vend<=12'd1030; vtotal<=12'd1065;
	    end

	    3'd4: begin
		// 1600x1024@60Hz 108.333MHz M=13 n=6
		hpix<=12'd1600; hstart<=12'd1620; hend<=12'd1655; htotal<=12'd1700;
		vpix<=12'd1024; vstart<=12'd1027; vend<=12'd1063; vtotal<=12'd1066;
	    end

		 3'd5: begin
		// "1920x1080@60" 148.5MHz 1920 1960 2016 2200 1080 1082 1088 1125
		hpix<=12'd1920; hstart<=12'd1960; hend<=12'd2016; htotal<=12'd2200;
		vpix<=12'd1080; vstart<=12'd1082; vend<=12'd1088; vtotal<=12'd1125;
	    end
		 
		3'd7: begin
		// Test
		hpix<=12'd15; hstart<=12'd19; hend<=12'd23; htotal<=12'd27;
		vpix<=12'd15; vstart<=12'd19; vend<=12'd23; vtotal<=12'd27;
		end

	    default: begin
		// 800x600@75Hz 50.0MHz
		hpix<=12'd800;  hstart<=12'd840;  hend<=12'd968;  htotal<=12'd1056;
		vpix<=12'd600;  vstart<=12'd601;  vend<=12'd605;  vtotal<=12'd628;
	    end
	endcase
	end
endmodule

module vgaTiming(dotclk, reset, mode, x, y, visible, hsync, vsync);
	input dotclk;
	input reset;
	input [2:0] mode;
	output [11:0] x, y;
	output visible;
	output hsync, vsync;

	reg visible;
	reg _enable;
	reg [2:0] _mode;

	wire [11:0] _hpix, _hstart, _hend, _htotal;
	wire [11:0] _vpix, _vstart, _vend, _vtotal;
	wire _xvis, _yvis, _newline, _newframe;
	wire hsync, vsync;

	vgaTable vt(
		.mode(mode),
		.hpix(_hpix),
		.hstart(_hstart),
		.hend(_hend),
		.htotal(_htotal),
		.vpix(_vpix),
		.vstart(_vstart),
		.vend(_vend),
		.vtotal(_vtotal)
		);

	vgaLine h(
		.dotclk(dotclk), 
		.reset(reset), 
		.enable(_enable),
		.npixels(_hpix),
		.s_start(_hstart),
		.s_end(_hend),
		.lineend(_htotal),
		.count(x),
		.sync(hsync),
		.tc(_newline),
		.visible(_xvis)
		);
	
	vgaLine v(
		.dotclk(dotclk), 
		.reset(reset), 
		.enable(_newline),
		.npixels(_vpix),
		.s_start(_vstart),
		.s_end(_vend),
		.lineend(_vtotal),
		.count(y),
		.sync(vsync),
		.tc(_newframe),
		.visible(_yvis)
		);

	// Change in visibility
	always @(posedge dotclk) //_xvis or _yvis)
		visible <= _xvis & _yvis;

	// Reset
	always @(posedge reset) begin
		// Only allow mode changes on reset
		_mode = mode;
		_enable <= 1'b1;
	end
	
endmodule

module vgaLine(dotclk, reset, enable, npixels, s_start, s_end, lineend, count, sync, tc, visible);
	input dotclk, reset, enable;
	input [11:0] npixels, s_start, s_end, lineend ;
	output [11:0] count;
	output tc;
	output sync, visible;

	// Mirror output values
	reg sync;
	reg visible;
	reg [11:0] count;
	reg tc;

	always @(count or lineend)
			tc <= (count == lineend);

	always @(posedge dotclk or posedge reset) begin
		if (reset) begin
			count <= 11'b0;
			visible <= 1'b0;
			sync <= 1'b0;
		end else if (enable) begin
			if (count == npixels) begin	// end of visible region
				sync <= 1'b0;
				visible <= 1'b0;
				count <= count + 11'b1;
			end else if (count == s_start) begin // sync start
				sync <= 1'b1;
				visible <= 1'b0;
				count <= count + 11'b1;
			end else if (count == s_end) begin	// sync end
				sync <= 1'b0;
				visible <= 1'b0;
				count <= count + 11'b1;
			end else if (count == lineend) begin // line end
				sync <= 1'b0;
				visible <= 1'b1; // visible region starts @ next pixel
				count <= 11'b0;
			end else begin
				sync <= sync;
				visible <= visible;
				count <= count + 11'b1;
			end
		end else begin
			sync <= sync;
			visible <= visible;
			count <= count;
		end
	end
endmodule


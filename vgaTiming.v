module vgaTiming(dotclk, reset, mode, x, y, visible, hsync, vsync);
	input dotclk;
	input reset;
	input [2:0] mode;
	output wire [11:0] x;
   output wire [11:0] y;
	output wire visible;
	output wire hsync, vsync;

	wire [11:0] _hpix, _hstart, _hend, _htotal;
	wire [11:0] _vpix, _vstart, _vend, _vtotal;
	wire _xvis, _yvis, _newline, _newframe;

	assign visible = _xvis & _yvis;

	vgaModes	vt(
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
		.enable(1'b1),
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
	
endmodule

module vgaLine(dotclk, reset, enable, npixels, s_start, s_end, lineend, count, sync, tc, visible);
	input dotclk, reset, enable;
	input [11:0] npixels, s_start, s_end, lineend ;
	output reg [11:0] count;
	output reg tc;
	output reg sync;
	output reg visible;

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


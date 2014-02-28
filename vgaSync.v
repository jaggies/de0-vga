module vgaSync(dotclk, reset, enable, npixels, s_start, s_end, lineend, count, sync, tc, visible);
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


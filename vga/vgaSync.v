module vgaSync(
	input dotclk, reset, enable,
	input [COUNTER_SIZE-1:0] npixels, s_start, s_end, lineend,
	output wire [COUNTER_SIZE-1:0] count,
	output reg tc,
	output reg sync,
	output reg visible
);
parameter COUNTER_SIZE = 12;
parameter FRACTION_SIZE = 8; // half-bit error must happen less frequently than visible region
localparam BITS = COUNTER_SIZE + FRACTION_SIZE;

reg [BITS - 1 : 0] position;
reg [COUNTER_SIZE - 1 : 0] dotCount;

// Real fraction is 1+fraction to avoid roundoff error. Zoom factor is 1.0 by default
reg [FRACTION_SIZE - 1 : 0] fraction = {FRACTION_SIZE{1'b1}};
wire [COUNTER_SIZE - 1 : 0] one;
assign one = {{COUNTER_SIZE-1{1'b0}}, 1'b1};
assign count = position[BITS-1:FRACTION_SIZE];

// Fractional increase can be 0+ to ensure zoom factor is always >= 1.
// There's an implied '1' in the MSB to prevent minimization.
wire [BITS-1:0] increment;
assign increment[BITS - 1 : 0] = {{COUNTER_SIZE{1'b0}}, fraction};

always @ (dotCount or lineend)
	tc <= (dotCount == lineend);

always @ (dotCount or npixels)
	visible <= dotCount < npixels;

always @(posedge dotclk or posedge reset) begin
	if (reset) begin
		dotCount <= 0;
		position <= 0;
		sync <= 1'b0;
	end else if (enable) begin
		if (dotCount == npixels) begin	// end of visible region
			sync <= 1'b0;
			dotCount <= dotCount + one;
		end else if (dotCount == s_start) begin // sync start
			sync <= 1'b1;
			dotCount <= dotCount + one;
		end else if (dotCount == s_end) begin	// sync end
			sync <= 1'b0;
			dotCount <= dotCount + one;
		end else if (dotCount == lineend) begin // line end
			sync <= 1'b0;
			dotCount <= 0;
			position <= 0; // TODO: allow offset for zooming
		end else begin
			sync <= sync;
			dotCount <= dotCount + one;
			position <= position + increment + {{BITS-1{1'b0}}, 1'b1} ; // + 1 to avoid roundoff error in LSB of fraction
		end
	end else begin
		sync <= sync;
		dotCount <= dotCount;
		position <= position;
	end
end
endmodule


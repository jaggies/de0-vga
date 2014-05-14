module vgaSync(
	input dotclk, reset, enable,
	input [COUNTER_SIZE-1:0] npixels, s_start, s_end, lineend,
	input wire [FRACTION_SIZE - 1 : 0] zoom,
	output wire [COUNTER_SIZE-1:0] count,
	output reg tc,
	output reg sync,
	output reg visible
);
parameter COUNTER_SIZE = 12;
parameter FRACTION_SIZE = 8; // half-bit error must happen less frequently than visible region
localparam TOTAL_BITS = COUNTER_SIZE + FRACTION_SIZE;

reg [TOTAL_BITS - 1 : 0] position;
reg [COUNTER_SIZE - 1 : 0] dotCount;
wire [COUNTER_SIZE - 1 : 0] one;
assign one = {{COUNTER_SIZE-1{1'b0}}, 1'b1};
assign count = position[TOTAL_BITS-1:FRACTION_SIZE];

// Fractional increase can be 0+ to ensure zoom factor is always >= 1.
// There's an implied '1' in the MSB to prevent minimization.
wire [TOTAL_BITS-1:0] increment;
assign increment[TOTAL_BITS - 1 : 0] = {{COUNTER_SIZE{1'b0}}, zoom};

always @ (dotCount or lineend) begin
	tc <= (dotCount == lineend);
end

reg vdly;
always @ (dotCount or npixels or vdly) begin
	visible <= vdly;
    vdly <= dotCount <= npixels;
end

always @ (posedge dotclk) begin
    if (reset) begin
        dotCount <= 0;
        position <= 0;
    end else if (enable) begin
        dotCount <= dotCount == lineend ? {COUNTER_SIZE{1'b0}} : (dotCount + one);
        position <= (dotCount < npixels) ? (position + increment + {{TOTAL_BITS-1{1'b0}}, 1'b1}) : {TOTAL_BITS{1'b0}};
    end
end

always @(posedge dotclk or posedge reset) begin
	if (reset) begin
		sync <= 1'b0;
	end else if (enable) begin
        case (dotCount)
            npixels: sync <= 1'b0;
            s_start: sync <= 1'b1;
            s_end: sync <= 1'b0;
            lineend: sync <= 1'b0;
            default: sync <= sync;
        endcase
    end
end
endmodule


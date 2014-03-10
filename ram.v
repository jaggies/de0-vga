module ram(
	input wire clk,
	input wire [DATA_WIDTH-1:0] dataIn,
	output reg [DATA_WIDTH-1:0] dataOut,
	input [ADDR_WIDTH-1:0] addr,
	input [1:0] ds,
	input oe,
	input we
	);
parameter DATA_WIDTH = 16;
parameter ADDR_WIDTH = 8;
localparam HALFWIDTH = DATA_WIDTH>>1;
	
reg [HALFWIDTH-1:0] mem0 [0 : (1 << ADDR_WIDTH) - 1];
reg [HALFWIDTH-1:0] mem1 [0 : (1 << ADDR_WIDTH) - 1];

wire [ADDR_WIDTH-1:1] wordAddr;
assign wordAddr = addr[ADDR_WIDTH-1:1];
	
always @ (posedge clk) begin
	if (we == 1'b1) begin
		if (ds[0]) mem0[wordAddr] <= dataIn[HALFWIDTH-1:0];
		if (ds[1]) mem1[wordAddr] <= dataIn[DATA_WIDTH-1:HALFWIDTH];
	end
	dataOut <= oe ? {mem1[wordAddr], mem0[wordAddr]} : {DATA_WIDTH{1'bZ}};
end

endmodule

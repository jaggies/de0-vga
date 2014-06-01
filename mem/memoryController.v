module MemoryController(
	// Client 0 interface (highest priority)
	input wire client_clk,
	input wire [ADDR_BUS_WIDTH-1:0] addrIn,
	input wire [DATA_BUS_WIDTH-1:0] dataIn,
	output wire [DATA_BUS_WIDTH-1:0] dataOut,
	input wire en,
	input wire readReq,
	input wire writeReq,
	input [2:0] readSize, // number of words to read
	input [1:0] writeMask,
	output busy, // memory controller is busy

	// SDRAM interface
	input sd_clk,
	inout [15:0] sd_data,
	output reg [12:0] sd_addr,
	output reg [1:0] sd_dqm,
	output reg [1:0] sd_ba,
	output sd_cs,
	output sd_we,
	output sd_ras,
	output sd_cas
);
parameter ADDR_BUS_WIDTH = 32;
parameter DATA_BUS_WIDTH = 32;
parameter DEBUG = 0;
parameter WAIT = 20'h0;

// TODO: hook up SDRAM
always begin
	sd_ba <= 0;
	sd_dqm <= 0;
	sd_addr <= {13{1'bz}};
end
assign sd_cs = 0;
assign sd_we = 0;
assign sd_ras = 0;
assign sd_cas = 0;
assign sd_data = {16{1'bz}};

reg [31:0] ram [2048];
reg [31:0] cacheAddr = 32'hffffffff; // TODO: this must not be the first address accessed.
reg [31:0] data;
reg [19:0] waitState = WAIT;

assign busy = (cacheAddr != addrIn);
assign dataOut = (readReq && en) ? data : 32'hzzzzzzzz;

always @ (posedge client_clk) begin
	if (writeReq && en) begin
		ram[addrIn] <= dataIn;
	end
	if (!busy) begin
		waitState <= WAIT;
	end else begin
		waitState <= waitState - 20'd1;
		if (waitState == 0) cacheAddr <= addrIn;
	end
	data <= ram[addrIn];
end

endmodule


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

	// Client 1 interface (lowest priority)
	input wire client_clk_1,
	input wire [ADDR_BUS_WIDTH-1:0] addrIn_1,
	input wire [DATA_BUS_WIDTH-1:0] dataIn_1,
	output wire [DATA_BUS_WIDTH-1:0] dataOut_1,
	input wire en_1,
	input wire readReq_1,
	input wire writeReq_1,
	input [2:0] readSize_1, // number of words to read
	input [1:0] writeMask_1,
	output busy_1, // memory controller is busy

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
parameter MEMORY_ADDR_BITS = 12;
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

reg [31:0] ram [1<<MEMORY_ADDR_BITS] /* synthesis ramstyle = "no_rw_check" */;
reg [29:0] cacheAddr = 30'h3fffffff; // TODO: this must not be the first address accessed.
reg [19:0] waitState = WAIT;

// Memory interface 0
reg [31:0] data;
wire [29:0] wordAddr;
assign busy = (cacheAddr != addrIn[31:2]);
assign dataOut = (readReq && en) ? data : 32'hzzzzzzzz;
assign wordAddr = addrIn[31:2];
always @ (posedge client_clk) begin
	if (writeReq && en) begin
		ram[wordAddr] <= dataIn;
	end
	if (!busy) begin
		waitState <= WAIT;
	end else begin
		waitState <= waitState - 20'd1;
		if (waitState == 0) cacheAddr <= wordAddr;
	end
	data <= ram[wordAddr];
end

// Memory interface 1
reg [31:0] data_1;
wire [29:0] wordAddr_1;
assign busy_1 = 0; // TODO
assign dataOut_1 = (readReq_1 && en_1) ? data_1 : 32'hzzzzzzzz;
assign wordAddr_1 = addrIn_1[31:2];
always @ (posedge client_clk_1) begin
	data_1 <= ram[wordAddr_1];
end

endmodule


module MemoryController(
	// Client 0 interface (highest priority)
	input wire [ADDR_BUS_WIDTH-1:0] addrIn,
	input wire [DATA_BUS_WIDTH-1:0] dataIn,
	output wire [DATA_BUS_WIDTH-1:0] dataOut,
	input wire readReq,
	input wire writeReq,
	input [2:0] readSize, // number of words to read
	input [1:0] writeMask,
	output stall,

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
endmodule


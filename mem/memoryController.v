module MemoryController(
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
endmodule

module MemoryAccessClient(
	// Client interface
	input wire clientClk,
	input wire [ADDR_BUS_WIDTH-1:0] clientAddrIn,
	input wire [DATA_BUS_WIDTH-1:0] clientDataIn,
	output [DATA_BUS_WIDTH-1:0] clientDataOut,
	input clientReadReq,
	input clientWriteReq,
	input [2:0] clientDataReadSize, // number of words to read
	input [1:0] clientWriteMask,
	output clientWait,

	// Memory controller interface
	input wire mcClk,
	output reg [ADDR_BUS_WIDTH-1:0] mcAddr,
	input wire [DATA_BUS_WIDTH-1:0] mcDataIn,
	output [DATA_BUS_WIDTH-1:0] mcDataOut,
	output reg mcWrite,
	output reg mcRead,
	input wire mcWait);
	parameter ADDR_BUS_WIDTH = 32;
	parameter DATA_BUS_WIDTH = 32;

endmodule

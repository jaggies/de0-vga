module MemoryController(
	// Client 0 interface (highest priority)
	input wire client_clk,
	input wire [ADDR_BUS_WIDTH-1:0] addrIn,
	input wire [DATA_BUS_WIDTH-1:0] dataIn,
	output reg [DATA_BUS_WIDTH-1:0] dataOut,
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

// TODO: hook up SDRAM
always begin
	sd_ba <= 0;
	sd_dqm <= 0;
	sd_addr <= 0;
end
assign sd_cs = 0;
assign sd_we = 0;
assign sd_ras = 0;
assign sd_cas = 0;

assign sd_data = 16'd0;

reg [31:0] ram;

// Debug - add busy cycles
reg [20:0] counter;
assign busy = DEBUG && counter != 0;
always @ (posedge client_clk) begin
	counter <= counter + 21'b1;
end

always @ (posedge client_clk) begin
	if (writeReq) begin
		ram <= dataIn;
	end
	if (readReq) begin
		dataOut <= ram;
	end
end

endmodule


module cpu_bus(
	input clk,
	input [STATE_INDEX_WIDTH-1:0] state,
	output [1:0] ds,
	input [ADDR_BUS_WIDTH-1:0] addrIn, 
	input [REG_WIDTH-1:0] memoryIn, 
	input [DATA_BUS_WIDTH-1:0] memoryOut, 
	input [DATA_BUS_WIDTH-1:0] cpu_data_in, 
	output [DATA_BUS_WIDTH-1:0] cpu_data_out, 
	output [ADDR_BUS_WIDTH-1:0] cpu_addr_out);

`include "cpu_defs.v"
	
endmodule

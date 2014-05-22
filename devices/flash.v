module flash(
	wire clk,
	wire reset,
	input wire [22:0] cpu_addr_in,
	input wire [7:0] cpu_data_in,
	output wire [7:0] cpu_data_out,
	input wire cpu_read,
	input wire cpu_write,
	output reg busy,

	// Device connections
	output reg [22:0] daddr
	inout wire [7:0] dq,
	output wire ce_n,
	output wire oe_n,
	output wire we_n,
	output wire acc_wp_n,
	output wire reset_n,
	output wire byte_n, // hard-wired to GND
	input wire ry_by_n; // ready/busy line
	);

	
	

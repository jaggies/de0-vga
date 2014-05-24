module cpu_ram(
	output reg [WORD_SIZE-1:0] q,
	input [WORD_SIZE-1:0] d,
	input [ADDR_SIZE-1:0] write_address,
	input [ADDR_SIZE-1:0] read_address,
	input cs,
	input we,
	input clk1,
	input clk2
);
parameter ADDR_SIZE;
parameter WORD_SIZE;

reg [WORD_SIZE-1:0] mem [0 : (1<<ADDR_SIZE) - 1];

always @ (posedge clk1) begin
	if (we && cs) mem[write_address] <= d;
end

always @ (posedge clk2) begin
	q <= mem[read_address];
end

endmodule

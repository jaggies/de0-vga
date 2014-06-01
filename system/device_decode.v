module device_decode(
	input [31:0] addr,
	output wire cs_ram,
	output wire cs_lut,
	output wire cs_config,
	output wire cs_gfx_control,
	output wire cs_text,
	output wire cs_flash);

assign cs_ram = addr >= 32'h00000000 && addr < 32'h07ffffff;
assign cs_lut = addr >= 32'h80000000 && addr < 32'h800002ff;
assign cs_config = addr >= 32'h80000400 && addr < 32'h800004ff;
assign cs_gfx_control = addr >= 32'h80001000 && addr < 32'h80001fff;
assign cs_text = addr >= 32'h80010000 && addr < 32'h8001ffff;
assign cs_flash = addr >= 32'hff800000 && addr < 32'hffffffff;

endmodule


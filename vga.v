// Copyright (C) 1991-2014 Altera Corporation
// Your use of Altera Corporation's design tools, logic functions 
// and other software and tools, and its AMPP partner logic 
// functions, and any output files from any of the foregoing 
// (including device programming or simulation files), and any 
// associated documentation or information are expressly subject 
// to the terms and conditions of the Altera Program License 
// Subscription Agreement, Altera MegaCore Function License 
// Agreement, or other applicable license agreement, including, 
// without limitation, that your use is for the sole purpose of 
// programming logic devices manufactured by Altera and sold by 
// Altera or its authorized distributors.  Please refer to the 
// applicable agreement for further details.

// PROGRAM		"Quartus II 64-Bit"
// VERSION		"Version 13.1.4 Build 182 03/12/2014 SJ Web Edition"
// CREATED		"Sat May  3 01:46:22 2014"

module vga(
	RESET,
	CLOCK_50,
	MODE,
	SW,
	VGA_HSYNC,
	VGA_VSYNC,
	sd_cs,
	sd_we,
	sd_ras,
	sd_cas,
	VGA_BLANK_N,
	VGA_DOTCLK,
	VGA_SYNC_N,
	FAN_CTL,
	LED,
	sd_addr,
	sd_ba,
	sd_data,
	sd_dqm,
	VGA_BLU,
	VGA_GRN,
	VGA_RED
);

input wire	RESET;
input wire	CLOCK_50;
input wire	MODE;
input wire	[3:0] SW;
output wire	VGA_HSYNC;
output wire	VGA_VSYNC;
output wire	sd_cs;
output wire	sd_we;
output wire	sd_ras;
output wire	sd_cas;
output wire	VGA_BLANK_N;
output wire	VGA_DOTCLK;
output wire	VGA_SYNC_N;
output wire	FAN_CTL;
output wire	[7:0] LED;
output wire	[12:0] sd_addr;
output wire	[1:0] sd_ba;
inout wire	[15:0] sd_data;
output wire	[1:0] sd_dqm;
output wire	[7:0] VGA_BLU;
output wire	[7:0] VGA_GRN;
output wire	[7:0] VGA_RED;

wire	[11:0] column;
wire	[31:0] cpu_addr;
wire	cpu_clk;
wire	[15:0] cpu_data_in;
wire	[15:0] cpu_data_out;
wire	[1:0] cpu_ds;
wire	cpu_read;
wire	cpu_write;
wire	dotclk;
wire	dotclk_adj;
wire	overlay;
wire	[11:0] row;
wire	rst;
wire	sdram_clk;
wire	[3:0] test;
wire	[31:0] cpu_r0;
wire	[31:0] cpu_r1;
wire	[31:0] cpu_r2;
wire	[31:0] cpu_r3;
wire	[31:0] cpu_r4;
wire	[31:0] cpu_r5;
wire	[31:0] cpu_r6;
wire	[31:0] cpu_r7;

wire cpu_overlay;
debug debug_cpu (
	.clk(dotclk),
	.en(SW[0]),
	.data0(cpu_r0),
	.data1(cpu_r1),
	.data2(cpu_r2),
	.data3(cpu_r3),
	.data4(cpu_r4),
	.data5(cpu_r5),
	.data6(cpu_r6),
	.data7(cpu_r7),
	.rasterX(column),
	.rasterY(row),
	.videoOut(cpu_overlay));
	defparam	debug_cpu.REGISTER_WIDTH = 32;
	defparam	debug_cpu.X = 8;
	defparam	debug_cpu.Y = 32;

reg [11:0] maxRow = 0;
reg [11:0] maxCol = 0;

always @ (posedge dotclk) begin
	if (maxCol < column) maxCol <= column;
	if (maxRow < row) maxRow <= row;
end

wire cs_ram;
wire cs_lut;
wire cs_config;
wire cs_gfx_control;
wire cs_flash;

device_decode memmap(cpu_addr, cs_ram, cs_lut, cs_config, cs_gfx_control, cs_flash);

wire raster_overlay;
debug debug_raster (
	.clk(dotclk),
	.en(SW[0]),
	.data0({20'd0, maxCol}),
	.data1({20'd0, maxRow}),
	.data2(sd_addr),
	.data3(sd_data),
	.data4(32'b0),
	.data5(32'b0),
	.data6(32'b0),
	.data7(32'b0),
	.rasterX(column),
	.rasterY(row),
	.videoOut(raster_overlay));
	defparam	debug_raster.REGISTER_WIDTH = 32;
	defparam	debug_raster.X = 96;
	defparam	debug_raster.Y = 32;

assign overlay = cpu_overlay | raster_overlay;

pll	inst(
	.inclk0(CLOCK_50),
	.c0(dotclk),
	.c1(sdram_clk),
	.c2(cpu_clk),
	.c3(dotclk_adj));
    
mode vgaMode(
	.clk(MODE),
	.out(test));

cpu1632	cpu (
	.reset(rst),
	.cpu_clk(cpu_clk),
	.cpu_data_in(cpu_data_in),
	.cpu_read(cpu_read),
	.cpu_write(cpu_write),
	._r0(cpu_r0),
	._r1(cpu_r1),
	._r2(cpu_r2),
	._r3(cpu_r3),
	._r4(cpu_r4),
	._r5(cpu_r5),
	._r6(cpu_r6),
	._r7(cpu_r7),
	.cpu_addr_out(cpu_addr),
	.cpu_data_out(cpu_data_out),
	.cpu_ds(cpu_ds));
	
pwm	fanctl(
	.clk(cpu_clk),
	.reset(rst),
	.pwm(FAN_CTL));
	defparam	fanctl.VALUE = 96;
	defparam	fanctl.WIDTH = 8;

ram	ram1(
	.clk(cpu_clk),
	.oe(cpu_read),
	.we(cpu_write),
	.addr(cpu_addr[14:1]),
	.dataIn(cpu_data_out),
	.ds(cpu_ds),
	.dataOut(cpu_data_in));
	defparam	ram1.ADDR_WIDTH = 14;
	defparam	ram1.DATA_WIDTH = 16;

vgaBlock	vga_block_inst(
	.cpu_clk(cpu_clk),
	.cpu_we(cpu_write),
	.cpu_oe(cpu_read),
	.dotclk(dotclk),
	.overlay(overlay),
	.sd_clk(sdram_clk),
	.sd_data(sd_data),
	.test(test),
	.hsync(VGA_HSYNC),
	.vsync(VGA_VSYNC),
	.blank_n(VGA_BLANK_N),
	.sync_n(VGA_SYNC_N),
	.sd_cs(sd_cs),
	.sd_we(sd_we),
	.sd_ras(sd_ras),
	.sd_cas(sd_cas),
	.blu(VGA_BLU),
	.grn(VGA_GRN),
	.red(VGA_RED),
	.sd_addr(sd_addr),
	.sd_ba(sd_ba),
	.sd_dqm(sd_dqm),
	.x(column),
	.y(row));
	defparam	vga_block_inst.ADDR_SIZE = 24;
	defparam	vga_block_inst.COLOR_DEPTH = 8;
	defparam	vga_block_inst.VGA_MODE = 6;
	defparam	vga_block_inst.WORD_SIZE = 16;
	defparam	vga_block_inst.ZOOM_SIZE = 8;

assign	VGA_DOTCLK = dotclk_adj;
assign	LED[7:4] = test;
assign	LED[3:0] = SW[3:0];
assign rst = !RESET;

endmodule

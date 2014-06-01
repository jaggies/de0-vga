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
	// Buttons, switches and clocks
	input wire RESET,
	input wire CLOCK_50,
	input wire MODE,
	input wire [3:0] SW,

	// SDRAM interface
	output wire	sd_cs,
	output wire	sd_we,
	output wire	sd_ras,
	output wire	sd_cas,
	output wire	[12:0] sd_addr,
	output wire	[1:0] sd_ba,
	inout wire [15:0] sd_data,
	output wire	[1:0] sd_dqm,

	// Video output interface
	output wire	VGA_HSYNC,
	output wire	VGA_VSYNC,
	output wire	VGA_BLANK_N,
	output wire	VGA_DOTCLK,
	output wire	VGA_SYNC_N,
	output wire	[7:0] VGA_BLU,
	output wire	[7:0] VGA_GRN,
	output wire	[7:0] VGA_RED,

	// Blinky lights and misc
	output wire	FAN_CTL,
	output wire	[7:0] LED,
	output [6:0] HEX0,
	output [6:0] HEX1,
	output [6:0] HEX2,
	output [6:0] HEX3,
	output [6:0] HEX4,
	output [6:0] HEX5,
	output [6:0] HEX6,
	output [6:0] HEX7
);

`include "cpu/cpu_defs.v"
wire	[11:0] column;
wire	cpu_clk;
wire	[ADDR_BUS_WIDTH-1:0] cpu_addr;
wire	[DATA_BUS_WIDTH-1:0] cpu_data_in;
wire	[DATA_BUS_WIDTH-1:0] cpu_data_out;
wire	[3:0] cpu_ds;
wire	cpu_read;
wire	cpu_write;
wire	dotclk;
wire	dotclk_adj;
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

wire [31:0] regs [8];
assign regs[0] = cpu_r0;
assign regs[1] = cpu_r1;
assign regs[2] = cpu_r2;
assign regs[3] = cpu_r3;
assign regs[4] = cpu_r4;
assign regs[5] = cpu_r5;
assign regs[6] = cpu_r6;
assign regs[7] = cpu_r7;

hex2led led(
    .data(regs[SW[3:1]]),
    .en(8'hff & {8{FAN_CTL}}), // 50% duty cycle
    .hex0(HEX0), .hex1(HEX1), .hex2(HEX2), .hex3(HEX3),
    .hex4(HEX4), .hex5(HEX5), .hex6(HEX6), .hex7(HEX7));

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
wire cs_text;
wire cs_flash;

wire memory_busy;

device_decode memmap(cpu_addr, cs_ram, cs_lut, cs_config, cs_gfx_control, cs_text, cs_flash);

wire raster_overlay;
debug debug_raster (
	.clk(dotclk),
	.en(SW[0]),
	.data0({20'd0, maxCol}),
	.data1({20'd0, maxRow}),
	.data2(sd_addr),
	.data3(sd_data),
	.data4(videoAddr),
	.data5({cpu_ds, {4{cpu_read}}, {4{cpu_write}}}),
	.data6(cpu_addr),
	.data7(cpu_data_out),
	.rasterX(column),
	.rasterY(row),
	.videoOut(raster_overlay));
	defparam	debug_raster.REGISTER_WIDTH = 32;
	defparam	debug_raster.X = 96;
	defparam	debug_raster.Y = 32;

pll inst(
	.inclk0(CLOCK_50),
	.c0(dotclk),
	.c1(sdram_clk),
	.c2(cpu_clk),
	.c3(dotclk_adj));
    
mode vgaMode(
	.clk(cpu_clk),
	.in(!MODE),
	.out(test));

cpu1632 cpu (
	.reset(rst),
	.cpu_clk(cpu_clk),
	.bus_wait(memory_busy),
	.cpu_data_in(cpu_data_in),
	.cpu_data_out(cpu_data_out),
	.cpu_addr_out(cpu_addr),
	.cpu_ds(cpu_ds),
	.cpu_read(cpu_read),
	.cpu_write(cpu_write),
	._r0(cpu_r0),
	._r1(cpu_r1),
	._r2(cpu_r2),
	._r3(cpu_r3),
	._r4(cpu_r4),
	._r5(cpu_r5),
	._r6(cpu_r6),
	._r7(cpu_r7));

MemoryController mc(
	// CPU interface
	.client_clk(cpu_clk),
	.addrIn(cpu_addr),
	.dataIn(cpu_data_out),
	.dataOut(cpu_data_in),
	.en(cs_ram),
	.readReq(cpu_read),
	.writeReq(cpu_write),
	.readSize(3'b1),
	.writeMask(4'b1111),
	.busy(memory_busy),

	// SDRAM interface
	.sd_clk(sdram_clk),
	.sd_data(sd_data),
	.sd_addr(sd_addr),
	.sd_dqm(sd_dqm),
	.sd_ba(sd_ba),
	.sd_cs(sd_cs),
	.sd_we(sd_we),
	.sd_ras(sd_ras),
	.sd_cas(sd_cas));
	
pwm fanctl(
	.clk(cpu_clk),
	.reset(rst),
	.pwm(FAN_CTL));
	defparam	fanctl.VALUE = 96;
	defparam	fanctl.WIDTH = 8;

wire [ADDR_BUS_WIDTH-1:0] videoAddr;
wire [DATA_BUS_WIDTH-1:0] videoData;
wire videoRead;
wire videoStall;

VgaBlock vgaBlock(
	//.reset(rst),
	.cpuClk(cpu_clk),
	.cs_lut(cs_lut),
	.cs_text(cs_text),
	.cpuAddr(cpu_addr),
	.cpuDataOut(cpu_data_in),
	.cpuDataIn(cpu_data_out),
	.cpuRead(cpu_read),
	.cpuWrite(cpu_write),
	.videoAddr(videoAddr),
	.videoData(videoData),
	.videoRead(videoRead),
	.stall(videoStall),
	.dotclk(dotclk),
	.overlay({cpu_overlay, raster_overlay}),
	.x(column),
	.y(row),
	.red(VGA_RED),
	.grn(VGA_GRN),
	.blu(VGA_BLU),
	.hsync(VGA_HSYNC),
	.vsync(VGA_VSYNC),
	.blank_n(VGA_BLANK_N),
	.sync_n(VGA_SYNC_N),
	.test(test));
	defparam	vgaBlock.ADDR_SIZE = ADDR_BUS_WIDTH;
	defparam	vgaBlock.COLOR_DEPTH = 8;
	defparam	vgaBlock.VGA_MODE = 5;
	defparam	vgaBlock.WORD_SIZE = DATA_BUS_WIDTH;
	defparam	vgaBlock.ZOOM_SIZE = 8;

assign	VGA_DOTCLK = dotclk_adj;
assign	LED[7:4] = test;
assign	LED[3:0] = SW[3:0];
assign rst = !RESET;

endmodule

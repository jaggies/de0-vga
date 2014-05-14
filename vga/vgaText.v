module vgaText(
	input dotclk,
	input cpu_clk,
	input [ADDR_SIZE-1:0] addr,
	inout [WORD_SIZE-1:0] data,
	input cs,
	input we,
	input oe,
	input test,
	input [11:0] rasterX,
	input [11:0] rasterY,
	output videoOut);
parameter ADDR_SIZE = 14;
parameter FONT_HEIGHT = 16;
parameter WORD_SIZE = 8;

reg [WORD_SIZE-1:0] char;

// TODO: Move address calculation to font file...
always @ (posedge dotclk) begin
	// 8 x 16 font
	//re_addr <= {rasterY[10:4], rasterX[10:3]};
	// 16 x 16 font
	re_addr <= {rasterY[10:4], rasterX[11:4]};
end

reg [7:0] data_in;
wire [7:0] data_out;
reg [ADDR_SIZE-1:0] wr_addr = 0;
reg [ADDR_SIZE-1:0] re_addr = 0;
reg write;

dual_clock_ram ram(
	.d(data_in),
	.q(data_out),
	.write_address(wr_addr),
	.read_address(re_addr),
	.we(write),
	.clk1(cpu_clk),
	.clk2(dotclk));
	defparam ram.ADDR_SIZE = ADDR_SIZE;
	defparam ram.WORD_SIZE = WORD_SIZE;

// Test for memory block write
always @ (posedge cpu_clk) begin
	reg init = 0;
	reg [2:0] state = 0;
	if (!init) begin
		case (state)
			0: begin
				write <= 0;
				data_in <= charAt(wr_addr[7:0]);
				state <= 1;
			end
			1: begin
				write <= 1;
				state <= 2;
			end
			2: begin
				write <= 0;
				state <= 0;
				wr_addr <= wr_addr + {{(ADDR_SIZE-1){1'b0}},1'b1};
			end
		endcase
		if (wr_addr > 14'h0f) init <= 1;
	end
end

//assign data = (cs && oe) ? ram[addr] : {WORD_SIZE{1'bz}};

always @ (posedge dotclk) begin
	case (test)
		1'b0: char <= data_out;
		1'b1: char <= {rasterY[7:4], rasterX[6:3]};
	endcase
end

function [7:0] charAt(input wire [ADDR_SIZE-1:0] idx);
	case (idx[7:0])
		8'h0: charAt = 8'h48; // H
		8'h1: charAt = 8'h65; // e
		8'h2: charAt = 8'h6c; // l
		8'h3: charAt = 8'h6c; // l
		8'h4: charAt = 8'h6f; // o
		8'h5: charAt = 8'h2c; // ,
		8'h6: charAt = 8'h20; //
		8'h7: charAt = 8'h57; // W
		8'h8: charAt = 8'h6f; // o
		8'h9: charAt = 8'h72; // r
		8'ha: charAt = 8'h6c; // l
		8'hb: charAt = 8'h64; // d
		8'hc: charAt = 8'h21; // !
		default: charAt = 8'h20;
	endcase
endfunction

font16x16 text(
//font8x16 text(
	.clk(dotclk), 
	.char(char), 
	.rasterX(rasterX), 
	.rasterY(rasterY), 
	.fontBit(videoOut)
	);

endmodule

module dual_clock_ram(
	output reg [7:0] q,
	input [7:0] d,
	input [ADDR_SIZE-1:0] write_address, read_address,
	input we, clk1, clk2
);
parameter ADDR_SIZE;
parameter WORD_SIZE;

reg [ADDR_SIZE-1:0] read_address_reg;
reg [7:0] mem [0 : (1<<ADDR_SIZE) - 1];

always @ (posedge clk1) begin
	if (we) mem[write_address] <= d;
end

always @ (posedge clk2) begin
	q <= mem[read_address_reg];
	read_address_reg <= read_address;
end

endmodule

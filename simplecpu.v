module simpleCpu(
	// Basic CPU signals
	input wire reset,
	input wire cpu_clk,
	input [DATA_WIDTH-1:0] cpu_data_in,
	output reg [DATA_WIDTH-1:0] cpu_data_out,
	output reg [ADDR_WIDTH-1:0] cpu_addr,
	output reg cpu_read,
	output reg cpu_write,
	
	// For debugging purposes. TODO: Remove these someday...
	output [REG_WIDTH-1:0] _pc,
	output [REG_WIDTH-1:0] _r0,
	output [REG_WIDTH-1:0] _r1,
	output [REG_WIDTH-1:0] _r2,
	output [REG_WIDTH-1:0] _r3,
	output [REG_WIDTH-1:0] _state,
	output [7:0] status
);

parameter DATA_WIDTH = 16;
parameter ADDR_WIDTH = 24;
parameter REG_WIDTH = 32;
localparam GP_NREGS = 16;
localparam GP_PC = GP_NREGS - 1;
localparam GP_SP = GP_NREGS - 2;
localparam INSTR_WIDTH = 32;
localparam [(REG_WIDTH - DATA_WIDTH)-1:0] REG_PAD = 0;

// Register pseudonyms
localparam R0 = 4'h0;
localparam R1 = 4'h1;
localparam R2 = 4'h2;
localparam R3 = 4'h3;
localparam R4 = 4'h4;
localparam R5 = 4'h5;
localparam R6 = 4'h6;
localparam R7 = 4'h7;
localparam R8 = 4'h8;
localparam R9 = 4'h9;
localparam R10 = 4'ha;
localparam R11 = 4'hb;
localparam R12 = 4'hc;
localparam R13 = 4'hd;
localparam R14 = 4'he;
localparam R15 = 4'hf;
localparam SP = R14;
localparam PC = R15;

// Instruction decode variables:
// 	Format16: [op][dst][src][data16]
// 	Format24: [op][dst][data24]
wire [3:0] opCode = instr[31:28];
wire [3:0] dstReg = instr[27:24];
wire [3:0] srcReg = instr[23:20];
wire [23:0] data24 = instr[23:0];

// Storage
reg [REG_WIDTH-1:0] REGS [GP_NREGS-1:0];
reg [INSTR_WIDTH-1:0] instr; // current instruction
reg [3:0] state = FETCH;
reg carry, zero, lt, gt, eq;
reg [4:0] i; // for reset

assign status = {3'b0, carry, zero, lt, gt, eq};

// Debugging
assign _pc = REGS[PC];
assign _r0 = REGS[0];
assign _r1 = REGS[1];
assign _r2 = REGS[2];
assign _r3 = REGS[3];
assign _state = state;

// Instructions
localparam NOP    = 4'h0;
localparam MOVIU	= 4'h1; // MOVIU Rx, data24 : Rx <= UNSIGNED(data24)
localparam MOVIS	= 4'h2; // MOVIS Rx, data24 : Rx <= SIGNED(data24)
localparam STORL	= 4'h3; // STORL (Rx), Ry : (Rx) <= Ry[15:0]
localparam LOADL  = 4'h4; // LOADL Ry, (Rx) : Ry[15:0] <= (Rx)
localparam ADDIU	= 4'h5; // ADDI Rx, data24 : Rx <= Rx + UNSIGNED(data24)
localparam CMPIU	= 4'h6; // CMPIU Rx, data24 : eq <= Rx[23:0] == UNSIGNED(data24), lt <= ...
localparam JLI		= 4'h7; // JLI data24 : pc <= lt ? pc + SIGNED(sdata24)
localparam JR		= 4'h8; // JR Rx : pc <= Rx + data24
localparam HLT 	= 4'h9; // HALT

// States
localparam FETCH = 0;
localparam DECODE = 1;
localparam READ = 2;
localparam WRITE = 3;
localparam HALT = 4; 
`define SIGNED24(d) {{8{d[23]}}, d[23:0]}
`define UNSIGNED24(d) {{8{1'b0}}, d[23:0]}

always @ (posedge cpu_clk) begin
	if (reset) begin
		instr <= 0;
		state <= FETCH;
		carry <= 1'b0;
		zero <= 1'b0;
		lt <= 1'b0;
		gt <= 1'b0;
		eq <= 1'b0;
		for (i = 4'b0; i < 16; i = i + 5'b1) begin
			REGS[i] <= 0;
		end
	end else case (state)
		FETCH: begin
			cpu_read = 1'b0;
			cpu_write = 1'b0;
			// TODO: fetch from memory (instr <= mem[PC])
			case (REGS[PC])
				0 : instr <= {MOVIU, R0, 24'h000000}; // address
				1 : instr <= {MOVIU, R1, 24'h0}; // data
				2 : instr <= {STORL,(R0), R1, 20'h0};
				3 : instr <= {ADDIU, R0, 24'sh2}; // +2 for 16-bit word address
				4 : instr <= {ADDIU, R1, 24'sh1};
				5 : instr <= {CMPIU, R0, 24'hfffffe};
				6 : instr <= {JLI, 4'b0, -24'd4};
				7 : instr <= {NOP, 28'd0};
				8 : instr <= {HLT, 28'd0};
				default : instr <= {HLT, 28'd0};
			endcase
			state <= DECODE;
		end
		DECODE: begin
			case (opCode)
				MOVIU: begin 
					REGS[dstReg] <= `UNSIGNED24(data24);
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				MOVIS: begin
					REGS[dstReg] <= `SIGNED24(data24);
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				STORL: begin
					cpu_addr <= REGS[dstReg][ADDR_WIDTH-1:0];
					cpu_data_out <= REGS[srcReg][DATA_WIDTH-1:0];
					cpu_write <= 1'b1; 
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= WRITE;
				end
				LOADL: begin
					cpu_addr <= REGS[dstReg][ADDR_WIDTH-1:0];
					cpu_read <= 1'b1;
					state = READ;
					REGS[PC] <= REGS[PC] + 32'd1;
				end
				ADDIU: begin
					REGS[dstReg] <= REGS[dstReg] + `UNSIGNED24(data24);
					REGS[PC] <= REGS[PC] + 32'd1;
					state = FETCH;
				end
				CMPIU: begin
					lt <= REGS[dstReg] < `UNSIGNED24(data24);
					eq <= REGS[dstReg] == `UNSIGNED24(data24);
					gt <= REGS[dstReg] > `UNSIGNED(data24);
					zero <= REGS[dstReg][23:0] == 24'd0;
					carry <= 1'b0; // TODO
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				JLI: begin
					REGS[PC] <= REGS[PC] + (lt ? `SIGNED24(data24) : (32'd1));
					state <= FETCH;
				end
				JR: begin
					REGS[PC] <= REGS[dstReg] + `SIGNED24(data24);
					state <= FETCH;
				end
				NOP: begin
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				default: begin
					state <= HALT;
				end
			endcase
		end
		READ: begin // TODO: handle signed read
			REGS[dstReg] <= {REG_PAD, cpu_data_in};
			cpu_write <= 1'd0;
			cpu_read <= 1'd0;
			state <= FETCH;
		end
		WRITE: begin
			cpu_write <= 1'd0;
			cpu_read <= 1'd0;
			state <= FETCH;
		end
		HALT: begin
			REGS[PC] <= REGS[PC];
		end
	endcase
end
endmodule


	

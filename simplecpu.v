module simpleCpu(
	// Basic CPU signals
	input wire reset,
	input wire cpu_clk,
	input [DATA_WIDTH-1:0] cpu_data_in,
	output wire [DATA_WIDTH-1:0] cpu_data_out,
	output reg [ADDR_WIDTH-1:0] cpu_addr,
	output reg cpu_read,
	output reg cpu_write,
	
	// For debugging purposes. TODO: Remove these someday...
	output [REG_WIDTH-1:0] _r0,
	output [REG_WIDTH-1:0] _r1,
	output [REG_WIDTH-1:0] _r2,
	output [REG_WIDTH-1:0] _r3,
	output [REG_WIDTH-1:0] _pc,
	output [REG_WIDTH-1:0] _state,
	output [7:0] status
);

parameter DATA_WIDTH = 16;
parameter ADDR_WIDTH = 24;
parameter REG_WIDTH = 32;
localparam GP_NREGS = 8;
localparam INSTR_WIDTH = 32;
localparam [(REG_WIDTH - DATA_WIDTH)-1:0] REG_PAD = 0;

// Register pseudonyms
localparam R0 = 3'h0;
localparam R1 = 3'h1;
localparam R2 = 3'h2;
localparam R3 = 3'h3;
localparam R4 = 3'h4;
localparam R5 = 3'h5;
localparam R6 = 3'h6;
localparam R7 = 3'h7;
localparam SP = R6;
localparam PC = R7;

// Instruction decode variables:
// 	Format16: [op][dst][src][data16]
// 	Format24: [op][dst][data24]
wire [4:0] opCode = instr[31:27];
wire [3:0] dstReg = instr[26:24];
wire [3:0] srcReg = instr[23:21];
wire [23:0] data24 = instr[23:0];

// Storage
reg [REG_WIDTH-1:0] REGS [GP_NREGS-1:0];
reg [INSTR_WIDTH-1:0] instr; // current instruction
reg [3:0] state = FETCH;
reg carry, zero, lt, gt, eq;
reg [4:0] i; // for reset
reg [DATA_WIDTH-1:0] cpu_data;

assign cpu_data_out = cpu_write ? cpu_data : {DATA_WIDTH{1'bZ}};
assign status = {3'b0, carry, zero, lt, gt, eq};

// Debugging
assign _pc = REGS[PC];
assign _r0 = REGS[0];
assign _r1 = REGS[1];
assign _r2 = REGS[2];
assign _r3 = REGS[3];
assign _state = state;

// Instructions
localparam NOP    = 5'h00;
localparam MOVIU	= 5'h01; // MOVIU Rx, data24 : Rx <= UNSIGNED(data24)
localparam MOVIS	= 5'h02; // MOVIS Rx, data24 : Rx <= SIGNED(data24)
localparam STORL	= 5'h03; // STORL (Rx), Ry : (Rx) <= Ry[15:0]
localparam LOADL  = 5'h04; // LOADL Ry, (Rx) : Ry[15:0] <= (Rx)
localparam ADDI	= 5'h05; // ADDI Rx, data24 : Rx <= Rx + SIGNED(data24)
localparam ADDIU	= 5'h06; // ADDIU Rx, data24 : Rx <= Rx + UNSIGNED(data24)
localparam AND    = 5'h07; // AND Rx, Ry : Rx <= Rx & Ry
localparam OR     = 5'h08; // OR Rx, Ry : Rx <= Rx | Ry
localparam NOT    = 5'h09; // NOT Rx, Ry : Rx <= ~Ry
localparam CMP		= 5'h0a; // CMPIU Rx, Ry : {eq,lt,gt} <= Rx cmp Ry
localparam CMPIU	= 5'h0b; // CMPIU Rx, data24 : eq <= Rx[23:0] == UNSIGNED(data24), lt <= ...
localparam JLI		= 5'h0c; // JLI data24 : pc <= lt ? pc + SIGNED(sdata24)
localparam JR		= 5'h0d; // JR Rx, data24 : pc <= Rx + data24
localparam JSR		= 5'h0e; // JSR Rx, data24 : Rx <= pc, pc <= pc + SIGNED(data24)
localparam RSR		= 5'h0f; // RSR Rx : pc <= Rx
localparam PUSH	= 5'h10; // PUSH Rx : (sp) <= Rx, sp <= sp - 4
localparam POP		= 5'h11; // POP Rx : Rx < (sp), sp <= sp + 4
localparam HLT 	= 5'h1f; // HALT

// States
localparam FETCH = 0;
localparam DECODE = 1;
localparam READ16 = 2;
localparam WRITE16 = 3;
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
		for (i = 4'b0; i < 8; i = i + 5'b1) begin
			REGS[i] <= 0;
		end
	end else case (state)
		FETCH: begin
			cpu_read = 1'b0;
			cpu_write = 1'b0;
			// TODO: fetch from memory (instr <= mem[PC])
			case (REGS[PC])
				0 : instr <= {MOVIU, R0, 24'h0}; // address
				1 : instr <= {MOVIU, R1, 24'h0}; // data
				2 : instr <= {STORL,(R0), R1, 21'h0};
				3 : instr <= {LOADL, R2, (R0), 21'h0};
				4 : instr <= {ADDIU, R0, 24'sh2}; // +2 for 16-bit word address
				5 : instr <= {ADDIU, R1, 24'sh1};
				6 : instr <= {CMPIU, R0, 24'hfffffe};
				7 : instr <= {JLI, 3'b0, -24'd5};
				8 : instr <= {NOP, 27'd0};
				9 : instr <= {HLT, 27'd0};
				default : instr <= {HLT, 27'd0};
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
					cpu_data <= REGS[srcReg][DATA_WIDTH-1:0];
					cpu_write <= 1'b1; 
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= WRITE16;
				end
				LOADL: begin
					cpu_addr <= REGS[dstReg][ADDR_WIDTH-1:0];
					cpu_read <= 1'b1;
					state = READ16;
					REGS[PC] <= REGS[PC] + 32'd1;
				end
				ADDI: begin
					{carry, REGS[dstReg]} <= {1'b0, REGS[dstReg]} + {1'b0,`SIGNED24(data24)};
					REGS[PC] <= REGS[PC] + 32'd1;
					state = FETCH;
				end
				ADDIU: begin
					{carry, REGS[dstReg]} <= {1'b0, REGS[dstReg]} + {1'b0,`UNSIGNED24(data24)};
					REGS[PC] <= REGS[PC] + 32'd1;
					state = FETCH;
				end
				AND: begin
					REGS[dstReg] <= REGS[dstReg] & REGS[srcReg];
					REGS[PC] <= REGS[PC] + 32'd1;
					state = FETCH;
				end
				OR: begin
					REGS[dstReg] <= REGS[dstReg] | REGS[srcReg];
					REGS[PC] <= REGS[PC] + 32'd1;
					state = FETCH;
				end
				NOT: begin
					REGS[dstReg] <= ~ REGS[srcReg];
					REGS[PC] <= REGS[PC] + 32'd1;
					state = FETCH;
				end
				CMP: begin
					lt <= REGS[dstReg] < REGS[srcReg];
					eq <= REGS[dstReg] == REGS[srcReg];
					gt <= REGS[dstReg] > REGS[srcReg];
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				CMPIU: begin
					lt <= REGS[dstReg] < `UNSIGNED24(data24);
					eq <= REGS[dstReg] == `UNSIGNED24(data24);
					gt <= REGS[dstReg] > `UNSIGNED24(data24);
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
		READ16: begin
			REGS[dstReg] <= {REG_PAD, cpu_data_in};
			cpu_write <= 1'd0;
			cpu_read <= 1'd0;
			state <= FETCH;
		end
		WRITE16: begin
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


	

module cpu1632(
	// Basic CPU signals
	input wire reset,
	input wire cpu_clk,
	input [DATA_WIDTH-1:0] cpu_data_in,
	output wire [DATA_WIDTH-1:0] cpu_data_out,
	output wire [ADDR_WIDTH-1:0] cpu_addr_out,
	output reg [1:0] cpu_ds,
	output reg cpu_read,
	output reg cpu_write,
	
	// For debugging purposes. TODO: Remove these someday...
	output [REG_WIDTH-1:0] _r0,
	output [REG_WIDTH-1:0] _r1,
	output [REG_WIDTH-1:0] _r2,
	output [REG_WIDTH-1:0] _r3,
	output [REG_WIDTH-1:0] _r4,
	output [REG_WIDTH-1:0] _r5,
	output [REG_WIDTH-1:0] _r6,
	output [REG_WIDTH-1:0] _r7,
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
wire [15:0] data16 = instr[15:0];
wire [2:0] opSize = instr[20:18]; // only valid for LOAD/STORE

// opMask - for load/store will be mapped
localparam SIZE_8  = 3'b000;
localparam SIZE_16 = 3'b001;
localparam SIZE_32 = 3'b010;

// Storage
reg [REG_WIDTH-1:0] REGS [GP_NREGS-1:0];
reg [INSTR_WIDTH-1:0] instr; // current instruction
reg carry, zero, lt, gt, eq;
reg [4:0] i; // for reset
reg [REG_WIDTH-1:0] cpu_data; // word for current write cycle
reg [ADDR_WIDTH-1:0] cpu_addr;
reg access32; // number of iterations to write a value

assign cpu_addr_out = cpu_addr;
assign cpu_data_out = cpu_write ? (access32 == 0 ? cpu_data[15:0] : cpu_data[31:16]) : {DATA_WIDTH{1'bZ}};
assign status = {3'b0, carry, zero, lt, gt, eq};

// Debugging
assign _r0 = REGS[0];
assign _r1 = REGS[1];
assign _r2 = REGS[2];
assign _r3 = REGS[3];
assign _r4 = REGS[4];
assign _r5 = REGS[5];
assign _r6 = REGS[6];
assign _r7 = REGS[7];
assign _state = state;

// Instructions
localparam NOP    = 5'h00;
localparam MOVIU	= 5'h01; // MOVIU Rx, data16 : Rx <= {data16, 16'b0}
localparam LOAD 	= 5'h02; // LOAD.sz (Rx), Ry : (Rx)[sz] <= Ry[sz]
localparam STORE  = 5'h03; // STORE.sz Ry, (Rx) : Ry[15:0] <= (Rx)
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
localparam SWAP	= 5'h12; // SWAP Rx : Rx[15:0] <=> Rx[31:16]
localparam MULT   = 5'h13; // MULT Rx,Ry : Rx:Ry <= Rx * Ry
localparam MOV    = 5'h14; // MOV Rx, Ry : Ry <= Rx
localparam HLT 	= 5'h1f; // HALT

// States
localparam FETCH = 0;
localparam DECODE = 1;
localparam READ = 2;
localparam WRITE_HI = 3;
localparam WRITE_LO = 4;
localparam READ_HI = 5;
localparam READ_LO = 6;
localparam HALT = 7; 
reg [3:0] state = FETCH;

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
			// Erase state variable for safety
			cpu_read = 1'b0; 
			cpu_write = 1'b0;
			cpu_ds <= 2'd0;
			access32 <= 0;
			// TODO: fetch from memory (instr <= mem[PC])
			case (REGS[PC][7:0])
				'h00 : instr <= {MOVIU, R0, 24'h00_0000}; // address
				'h01 : instr <= {MOVIU, R1, 24'h00_0000}; // data
				'h02 : instr <= {MOVIU, R3, 24'h00_0100}; // count = 0x1000000 (16MB)
				'h03 : instr <= {MOVIU, SP, 24'h00_0000};
				'h04 : instr <= {ADDI, SP, 24'h80}; // Stack starts at 0x80
				'h05 : instr <= {STORE,(R0), R1, SIZE_16, 18'h0};
				'h06 : instr <= {LOAD,  R2, (R0), SIZE_16, 18'h0};
				'h07 : instr <= {ADDI,  R0, 24'sh2}; // +2 for 16-bit word address
				'h08 : instr <= {ADDI,  R1, 24'sh1};
				'h09 : instr <= {CMP, R0, R3, 21'd0};
				'h0a : instr <= {JLI, 3'b0, -24'd5};
				'h0b : instr <= {NOP, 27'd0};
				'h0c : instr <= {MOVIU, R3, 8'h00, 16'h5678};
				'h0d : instr <= {ADDI, R3, 24'h1234};
				'h0e : instr <= {SWAP, R3, 24'd0};
				'h0f : instr <= {PUSH, R3, 24'd0};
				'h10 : instr <= {POP, R4, 24'd0};
				'h11 : instr <= {STORE, (R5), R3, SIZE_32, 18'h0};
				'h12 : instr <= {LOAD, R6, (R5), SIZE_32, 18'h0};
				'h13 : instr <= {MOVIU, R0, 24'h0};
				'h14 : instr <= {MOV, R1, R0, 21'h0};
				'h15 : instr <= {ADDIU, R0, 24'h123456};
				'h16 : instr <= {ADDIU, R1, 24'h876543};
				'h17 : instr <= {MULT, R0, R1, 21'd0};
				default : instr <= {HLT, 27'h0};
			endcase
			state <= DECODE;
		end
		DECODE: begin
			case (opCode)
				MOV : begin
					REGS[dstReg] <= REGS[srcReg];
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				MOVIU: begin 
					REGS[dstReg] <= { data16, 16'h0000 };
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				STORE: begin
					cpu_addr <= REGS[dstReg][ADDR_WIDTH-1:0];
					cpu_data <= REGS[srcReg];
					cpu_write <= 1'b1;
					cpu_ds = 2'b11; // TODO: handle individual bytes
					REGS[PC] <= REGS[PC] + 32'd1;
					access32 <= (opSize == SIZE_32);
					state <= (opSize == SIZE_32) ? WRITE_HI : WRITE_LO;
				end
				LOAD: begin
					cpu_addr <= REGS[dstReg][ADDR_WIDTH-1:0];
					cpu_read <= 1'b1;
					cpu_ds <= 2'b11; // always enable both lanes for read
					REGS[PC] <= REGS[PC] + 32'd1;
					access32 <= (opSize == SIZE_32);
					state <= (opSize == SIZE_32) ? READ_HI : READ_LO;
				end
				ADDI: begin
					{carry, REGS[dstReg]} <= {1'b0, REGS[dstReg]} + {1'b0,`SIGNED24(data24)};
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				ADDIU: begin
					{carry, REGS[dstReg]} <= {1'b0, REGS[dstReg]} + {1'b0,`UNSIGNED24(data24)};
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				AND: begin
					REGS[dstReg] <= REGS[dstReg] & REGS[srcReg];
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				OR: begin
					REGS[dstReg] <= REGS[dstReg] | REGS[srcReg];
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				MULT: begin
					{REGS[dstReg], REGS[srcReg]} <= {32'd0, REGS[dstReg]} * {32'd0, REGS[srcReg]};
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				NOT: begin
					REGS[dstReg] <= ~ REGS[srcReg];
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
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
				PUSH: begin
					cpu_data <= REGS[dstReg];
					cpu_addr <= REGS[SP][ADDR_WIDTH-1:0] - 24'd4;
					REGS[PC] <= REGS[PC] + 32'd1;
					REGS[SP] <= REGS[SP] - 32'd4; // stack grows downward
					cpu_ds <= 2'b11; // both lanes
					cpu_write <= 1'b1;
					access32 <= 1;
					state <= WRITE_HI;
				end
				POP: begin
					cpu_addr <= REGS[SP][ADDR_WIDTH-1:0];
					REGS[PC] <= REGS[PC] + 32'd1;
					REGS[SP] <= REGS[SP] + 32'd4;
					cpu_ds <= 2'b11; // both lanes
					cpu_read <= 1'b1;
					access32 <= 1;
					state <= READ_HI;
				end
				NOP: begin
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				SWAP: begin
					REGS[dstReg][31:16] <= REGS[dstReg][15:0];
					REGS[dstReg][15:0] <= REGS[dstReg][31:16];
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= FETCH;
				end
				default: begin
					state <= HALT;
				end
			endcase
		end
		READ_HI: begin
			REGS[dstReg][31:16] <= cpu_data_in;
			cpu_addr <= cpu_addr + 24'd2;
			access32 <= 0;
			state <= READ_LO;
		end
		READ_LO: begin
			REGS[dstReg][15:0] <= cpu_data_in;
			state <= FETCH;
		end
		WRITE_HI: begin
			cpu_addr <= cpu_addr + 24'd2;
			access32 <= 0;
			state <= WRITE_LO;
		end
		WRITE_LO: begin
			state <= FETCH;
		end
		HALT: begin
			REGS[PC] <= REGS[PC];
		end
	endcase
end
endmodule


	

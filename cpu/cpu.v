module cpu1632(
	// Basic CPU signals
	input wire reset,
	input wire cpu_clk,
	input [DATA_WIDTH-1:0] cpu_data_in,
	output wire [DATA_WIDTH-1:0] cpu_data_out,
	output wire [ADDR_WIDTH-1:0] cpu_addr_out,
	output wire [1:0] cpu_ds,
	output wire cpu_read,
	output wire cpu_write,
	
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
wire [26:0] data27 = instr[26:0];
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
reg access32; // number of iterations to write a value

assign cpu_addr_out = (state == READ) ? REGS[srcReg][ADDR_WIDTH-1:0] : REGS[dstReg][ADDR_WIDTH-1:0];
assign cpu_ds = 2'b11; // TODO
assign cpu_read = (state == READ);
assign cpu_write = (state == WRITE);
assign cpu_data_out = REGS[srcReg][15:0]; // FIXME!!!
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
localparam ADDI	= 5'h04; // ADDI Rx, data24 : Rx <= Rx + SIGNED(data24)
localparam ADDIU	= 5'h05; // ADDIU Rx, data24 : Rx <= Rx + UNSIGNED(data24)
localparam AND    = 5'h06; // AND Rx, Ry : Rx <= Rx & Ry
localparam OR     = 5'h07; // OR Rx, Ry : Rx <= Rx | Ry
localparam NOT    = 5'h08; // NOT Rx, Ry : Rx <= ~Ry
localparam CMP		= 5'h09; // CMPIU Rx, Ry : {eq,lt,gt} <= Rx cmp Ry
localparam CMPIU	= 5'h0a; // CMPIU Rx, data24 : eq <= Rx[23:0] == UNSIGNED(data24), lt <= ...
localparam JL		= 5'h0b; // JL data27 : pc <= lt ? pc + (SIGNED(sdata27) << 4) : pc + 4
localparam JNE    = 5'h0c; // JNE data27 : pc <= eq ? (pc + 4) : (pc + (SIGNED(sdata27) << 4))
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
localparam WRITE = 3;
localparam HALT = 7; 
reg [3:0] state = FETCH;

`define SIGNED24(d) {{8{d[23]}}, d[23:0]}
`define SIGNED27(d) {{5{d[26]}}, d[26:0]}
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
			// TODO: fetch from memory (instr <= mem[PC])
			case (REGS[PC][7:0])
				'h00 : instr <= {MOVIU, R0, 24'h00_0000}; // address
				'h01 : instr <= {MOVIU, R1, 24'h00_0000}; // data
				'h02 : instr <= {MOVIU, R3, 24'h00_0100}; // count = 0x01000000 (16MB)
				'h03 : instr <= {MOVIU, SP, 24'h00_0000};
				'h04 : instr <= {ADDI, SP, 24'h80}; // Stack starts at 0x80
				'h05 : instr <= {STORE, (R0), R1, SIZE_16, 18'h0};
				'h06 : instr <= {NOP, 27'd0};
				'h07 : instr <= {LOAD,  R2, (R0), SIZE_16, 18'h0};
				'h08 : instr <= {CMP, R2, R1, 21'd0};
				'h09 : instr <= {NOP, 27'd0};//{JNE, 27'hc0baad - 27'h09}; // pc < "c0baad" 
				'h0a : instr <= {ADDI,  R0, 24'sh2}; // +2 for 16-bit word address
				'h0b : instr <= {ADDI,  R1, 24'sh2};
				'h0c : instr <= {CMP, R0, R3, 21'd0};
				'h0d : instr <= {JL, -27'd7};
				'h0e : instr <= {NOP, 27'd0};
				'h0f : instr <= {MOVIU, R3, 8'h00, 16'h5678};
				'h10 : instr <= {ADDI, R3, 24'h1234};
				'h11 : instr <= {SWAP, R3, 24'd0};
				'h12 : instr <= {PUSH, R3, 24'd0};
				'h13 : instr <= {POP, R4, 24'd0};
				'h14 : instr <= {STORE, (R5), R3, SIZE_32, 18'h0};
				'h15 : instr <= {LOAD, R6, (R5), SIZE_32, 18'h0};
//				'h13 : instr <= {MOVIU, R0, 24'h0};
//				'h14 : instr <= {MOV, R1, R0, 21'h0};
//				'h15 : instr <= {ADDIU, R0, 24'h123456};
//				'h16 : instr <= {ADDIU, R1, 24'h876543};
//				'h17 : instr <= {MULT, R0, R1, 21'd0};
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
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= WRITE;
				end
				LOAD: begin
					REGS[PC] <= REGS[PC] + 32'd1;
					state <= READ;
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
				JL: begin
					REGS[PC] <= REGS[PC] + (lt ? `SIGNED27(data27) : (32'd1));
					state <= FETCH;
				end
				JNE: begin
					REGS[PC] <= REGS[PC] + (!eq ? `SIGNED27(data27) : (32'd1));
					state <= FETCH;
				end
				JR: begin
					REGS[PC] <= REGS[dstReg] + `SIGNED27(data27);
					state <= FETCH;
				end
				PUSH: begin
					REGS[PC] <= REGS[PC] + 32'd1;
					REGS[SP] <= REGS[SP] - 32'd4; // stack grows downward
					state <= FETCH;
				end
				POP: begin
					REGS[PC] <= REGS[PC] + 32'd1;
					REGS[SP] <= REGS[SP] + 32'd4;
					state <= FETCH;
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
		READ: begin
			REGS[dstReg] <= {16'd0, cpu_data_in};
			state <= FETCH;
		end
		WRITE: begin
			state <= FETCH;
		end
		HALT: begin
			REGS[PC] <= REGS[PC];
		end
	endcase
end
endmodule


	

module cpu1632(
	// Basic CPU signals
	input wire reset,
	input wire cpu_clk,
	input wire bus_wait,
	input [DATA_BUS_WIDTH-1:0] cpu_data_in,
	output reg [DATA_BUS_WIDTH-1:0] cpu_data_out,
	output reg [ADDR_BUS_WIDTH-1:0] cpu_addr_out,
	output reg [3:0] cpu_ds,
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
	output [REG_WIDTH-1:0] _r7
);

`include "cpu_defs.v"

// Debugging
assign _r0 = REGS[0];
assign _r1 = REGS[1];
assign _r2 = REGS[2];
assign _r3 = REGS[3];
assign _r4 = REGS[4];
assign _r5 = REGS[5];
assign _r6 = REGS[6];
assign _r7 = REGS[7];

// Storage
reg [REG_WIDTH-1:0] REGS [GP_NREGS-1:0];

//
// Exception triggers and vector
//
wire isIllegal, isUnaligned, isBadAccess;
wire [EXCEPTION_VECTOR_WIDTH-1:0] exceptionVector;

//
// CPU Control
//
wire enable = 1'b1;
wire [STATE_INDEX_WIDTH-1:0] state;
cpu_control control(reset, cpu_clk, enable, bus_wait, isIllegal, isUnaligned, isBadAccess, exceptionVector, state);

//
// Instruction fetch
//
// TODO: move is* to memory handler
wire [INSTR_WIDTH-1:0] instr;
cpu_fetch fetch(
	.reset(reset),
	.clk(cpu_clk),
	.en(state == STATE_FETCH || state == STATE_EXCEPTION),
	.pc(REGS[PC]),
	.exceptionVector(exceptionVector),
	.instr(instr),
	.isUnaligned(isUnaligned),
	.isBadAccess(isBadAccess));

//
// Instruction decode
//
wire [OPCODE_WIDTH-1:0] opCode;
wire [REG_INDEX_WIDTH-1:0] srcReg, dstReg;
wire [OP_SIZE_WIDTH-1:0] opSize;
wire isAluOp, isAluOp64, isMemReadOp, isMemWriteOp, isMemOp, isImmOp, isRegOp, isJmp;
wire [REG_WIDTH-1:0] immData;
cpu_decode decode1(
	.reset(reset),
	.clk(cpu_clk),
	.en(state == STATE_DECODE),
	.instr(instr),
	.opCode(opCode),
	.srcReg(srcReg),
	.dstReg(dstReg),
	.opSize(opSize),
	.isAluOp(isAluOp),
	.isAluOp64(isAluOp64),
	.isMemReadOp(isMemReadOp),
	.isMemWriteOp(isMemWriteOp),
	.isImmOp(isImmOp),
	.isRegOp(isRegOp),
	.isIllegal(isIllegal),
	.isJmp(isJmp),
	.immData(immData));

//
// ALU
//
wire carry, lt, gt, eq;
wire [REG_WIDTH-1:0] arg1, arg2, aluResultA, aluResultB;
wire [OPARG_WIDTH-1:0] opArgs;
wire isPushPop = (opCode == PUSH || opCode == POP);
assign arg1 = isPushPop ? REGS[SP] : REGS[dstReg];
assign arg2 = isImmOp ? immData : REGS[srcReg];
assign opArgs = srcReg;
cpu_alu alu1(reset, cpu_clk, state == STATE_ALU, opCode, opArgs, arg1, arg2, carry, lt, gt, eq, aluResultA, aluResultB);

//
// PC control
//
wire [REG_WIDTH-1:0] pcIncrement;
cpu_branch branch1(reset, cpu_clk, state == STATE_MEMORY, carry, lt, gt, eq, opCode, immData, pcIncrement);

always @ (posedge cpu_clk) begin
	if (reset) begin
		cpu_data_out <= {DATA_BUS_WIDTH{1'bz}};
		cpu_addr_out <= {ADDR_BUS_WIDTH{1'bz}};
		cpu_ds <= 4'b0000;
		cpu_read <= 1'b0;
		cpu_write <= 1'b0;
	end else if (state == STATE_RESET) begin
		integer i;
		for (i = 0; i < GP_NREGS; i = i + 1) begin
			REGS[i] <= 0;
		end
		cpu_addr_out <= 0;
		cpu_data_out <= 0;
		cpu_read <= 1'b0;
		cpu_write <= 1'b0;
	// TODO: Move read/write signal generation into control.v
	end else if (state == STATE_FETCH) begin
		cpu_read <= 1'b0;
	end else if (state == STATE_DECODE) begin
	end else if (state == STATE_MEMORY) begin
		cpu_ds <= 4'b1111; // All byte lanes enabled: TODO use size argument
		cpu_read <= isMemReadOp;
		cpu_write <= isMemWriteOp;
		if (isMemReadOp) begin
			cpu_addr_out <= REGS[isPushPop ? SP : srcReg] + immData;
		end else if (isMemWriteOp) begin
			cpu_addr_out <= REGS[isPushPop ? SP : dstReg] + immData;
			cpu_data_out <= REGS[isPushPop ? dstReg : srcReg];
		end
	end else if (state == STATE_ALU) begin
		cpu_read <= 1'b0;
		cpu_write <= 1'b0;
	end else if (state == STATE_FINALIZE) begin
		// FIXME: This is requires because CMP/CMPIU are ALU ops
		if (opCode != CMP && opCode != CMPIU) begin 
			if (isRegOp) begin
				REGS[dstReg] <= REGS[srcReg];
			end else if (isAluOp64) begin
				REGS[dstReg] <= aluResultA;
				REGS[srcReg] <= aluResultB;
			end else if (isAluOp) begin
				if (isPushPop) begin
					REGS[SP] <= aluResultA;
					if (opCode == POP) begin
						REGS[dstReg] <= cpu_data_in;
					end
				end else begin
					REGS[dstReg] <= aluResultA;
				end
			end else if (isMemReadOp) begin
				REGS[dstReg] <= cpu_data_in;
			end else if (isImmOp) begin
				REGS[dstReg] <= immData;
			end 
		end
		// TODO: this doesn't work for JR Rx
		REGS[PC] <= (isJmp ? 32'd0 : REGS[PC]) + pcIncrement;
		//cpu_addr_out <= (isJmp ? 32'd0 : REGS[PC]) + pcIncrement;
		cpu_read <= 1'b1; // Fetch
		cpu_write <= 1'b0;
	end else if (state == STATE_EXCEPTION) begin
		REGS[FP] <= REGS[PC]; // TODO: preserve FP on stack
		REGS[PC] <= exceptionVector;
		cpu_read <= 1'b1; // Fetch
		cpu_write <= 1'b0;
	end
end

endmodule


	

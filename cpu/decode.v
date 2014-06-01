module cpu_decode(
	input wire reset,
	input wire clk,
	input wire en,
	input wire [INSTR_WIDTH-1:0] instr,
	output reg [OPCODE_WIDTH-1:0] opCode,
	output reg [OP_SRC_WIDTH-1:0] srcReg,
	output reg [OP_DST_WIDTH-1:0] dstReg,
	output reg [OP_SIZE_WIDTH-1:0] opSize,
	output reg isAluOp, isAluOp64, isMemReadOp, isMemWriteOp, isImmOp, isRegOp, isIllegal,
	output reg isJmp,
	output reg [REG_WIDTH-1:0] immData
	);
	`include "cpu_defs.v"

	wire [OPCODE_WIDTH-1:0] _opCode;
	assign _opCode = instr[31:27];
	
	always @ (posedge clk) begin
		if (reset) begin
			{isAluOp, isAluOp64, isMemReadOp, isMemWriteOp, isImmOp, isRegOp, isIllegal} <= 7'b0;
		end else if (en) begin
			opCode <= _opCode;
			dstReg <= instr[26:24];
			srcReg <= instr[23:21];
			opSize <= instr[20:18]; // TODO: only defined for LOAD/STORE
			isAluOp <= _opCode >= AND && _opCode <= DIV
				|| _opCode == ADDI || _opCode == ADDIU
				|| _opCode == CMPIU || _opCode == SHIFT
				|| _opCode == PUSH || _opCode == POP; // re-use ALU for computing SP
			isAluOp64 <= _opCode == MULT || _opCode == DIV;
			isMemReadOp <= _opCode == LOAD || _opCode == POP;
			isMemWriteOp <= _opCode == STORE || _opCode == PUSH;
			isImmOp <= _opCode >= MOVIU && _opCode <= SHIFT;
			isRegOp <= _opCode >= XCHG && _opCode <= MOV;
			isJmp <= _opCode == JMP;
			case (_opCode)
				// Format16: [op][dst][src][00][data16]
				MOVIU: begin
					immData <= {instr[15:0], 16'd0};
					isIllegal <= 0;
				end

				// Format18: [op][dst][src][size][data18s]
				AND, OR, XOR, NOT, ADD, ADC, SUB, MULT, CMP, XCHG, MOV, LOAD, STORE: begin
					immData <= `SIGNED18(instr);
					isIllegal <= 0;
				end

				// Format24(signed): [op][dst][data24s]
				JR, JSR: begin
					immData <= `PCSIGNED24(instr);
					isIllegal <= 0;
				end
				ADDI, SHIFT: begin
					immData <= `SIGNED24(instr);
					isIllegal <= 0;
				end

				// Format24(unsigned): [op][dst][data24]
				PUSH, POP, ADDIU, CMPIU: begin
					case(_opCode)
						PUSH : immData <= -24'd4; // push to next SP address
						POP : immData <= 0; // pop from current SP address
						ADDIU, CMPIU: immData <= `UNSIGNED24(instr);
					endcase
					isIllegal <= 0;
				end

				// Format27: [op][data27s]
				HLT, JL, JNE, JMP: begin
					immData <= `PCSIGNED27(instr);
					isIllegal <= 0;
				end

				default: begin
					isIllegal <= 1;
				end
			endcase
		end
	end
endmodule

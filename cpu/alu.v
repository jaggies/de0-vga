module cpu_alu(
	input wire reset,
	input wire clk,
	input wire en,
	input wire [OPCODE_WIDTH-1:0] opCode,
	input wire [OPARG_WIDTH-1:0] opArgs, // currenly only used for shift
	input wire [REG_WIDTH-1:0] a,
	input wire [REG_WIDTH-1:0] b,
	output reg carry, lt, gt, eq,
	output reg [REG_WIDTH-1:0] aluResultA, aluResultB
	);
	`include "cpu_defs.v"
	always @ (posedge clk) begin
		if (reset) begin
			{ carry, lt, gt, eq } <= 4'b0;
			aluResultA <= {REG_WIDTH{1'b0}};
			aluResultB <= {REG_WIDTH{1'b0}};
		end else if (en) begin
			case (opCode)
				AND: 	aluResultA <= a & b;
				OR:	aluResultA <= a | b;
				XOR:	aluResultA <= a ^ b;
				NOT:	aluResultA <= ~a;
				ADD,ADDI,ADDIU:	{carry, aluResultA} <= {1'b0, a} + {1'b0, b};
				ADC: 	{carry, aluResultA} <= {1'b0, a} + {1'b0, b} + carry;
				SUB:	{carry, aluResultA} <= {1'b0, a} - {1'b0, b};
				MULT:	{aluResultA, aluResultB} <= a * b; 
				// DIV:	{ aluResultA, aluResultB } <= a / b;
				CMP, CMPIU: begin
					lt <= a < b;
					gt <= a > b;
					eq <= a == b;
				end
				SHIFT: begin
					case (opArgs)
						SHIFT_RIGHT_LOGICAL: {carry, aluResultA} <= {1'b0, a} >> b[4:0];
						SHIFT_RIGHT_ARITHMETIC: {carry, aluResultA} <= {1'b0, a} >>> b[4:0];
						SHIFT_LEFT_LOGICAL: {carry, aluResultA} <= {1'b0, a} << b[4:0];
						SHIFT_LEFT_ARITHMETIC: {carry, aluResultA} <= {1'b0, a} <<< b[4:0];
						default: {carry, aluResultA} <= {1'b0, a}; // TODO: Illegal instruction
					endcase
				end
				PUSH: begin
					aluResultA <= a - 32'd4;
				end
				POP: begin
					aluResultA <= a + 32'd4;
				end
				default: begin
					aluResultA <= aluResultA; 
					aluResultB <= aluResultB;
				end
			endcase
		end
	end
endmodule

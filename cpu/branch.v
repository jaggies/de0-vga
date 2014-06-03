module cpu_branch(
	input reset,
	input clk,
	input en,
	input carry, lt, gt, eq,
	input [OPCODE_WIDTH-1:0] opCode,
	input [REG_WIDTH-1:0] immIn,
	output reg [REG_WIDTH-1:0] pcIncrement
	);
	`include "cpu_defs.v"
	localparam PCINC = 32'd4; // advance to next word boundary
	always @ (posedge clk) begin
		if (reset) begin
			pcIncrement <= {REG_WIDTH{1'b0}};
		end else if (en) begin
			case (opCode)
				JL: begin
					pcIncrement <= lt ? immIn : PCINC;
				end
				JNE: begin
					pcIncrement <= !eq ? immIn : PCINC;
				end
				JR, JSR, JMP: begin
					pcIncrement <= immIn;
				end
				HLT: begin
					pcIncrement <= 0;
				end
				default: pcIncrement <= PCINC;
			endcase
		end
	end
endmodule

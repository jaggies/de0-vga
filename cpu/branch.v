module cpu_branch(
	input clk,
	input en,
	input carry, lt, gt, eq,
	input [OPCODE_WIDTH-1:0] opCode,
	input [REG_WIDTH-1:0] immIn,
	output reg [REG_WIDTH-1:0] pcIncrement
	);
	`include "cpu_defs.v"
	always @ (posedge clk) begin
		if (en) begin
			case (opCode)
				JL: begin
					pcIncrement <= lt ? immIn : 32'd1;
				end
				JNE: begin
					pcIncrement <= !eq ? immIn : 32'd1;
				end
				JR: begin
					pcIncrement <= immIn;
				end
				HLT: begin
					pcIncrement <= 0;
				end
				default: pcIncrement <= 1; // TODO: increment with proper addr width
			endcase
		end
	end
endmodule

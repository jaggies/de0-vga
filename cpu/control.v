module cpu_control(
	input wire clk,
	input wire en,
	input wire reset,
	input wire stall,
	output reg [STATE_INDEX_WIDTH-1:0] state
	);

	`include "defines.v"
	
	always @ (posedge clk) begin
		if (reset) begin
			state <= STATE_RESET;
		end else if (en) begin
			case (state)
				STATE_RESET: begin
					state <= STATE_FETCH;
				end
				
				STATE_FETCH: begin
					state <= STATE_DECODE;
				end
				
				STATE_DECODE: begin
					state <= STATE_ALU;
				end
				
				STATE_ALU: begin
					state <= STATE_MEMORY;
				end
				
				STATE_MEMORY: begin
					// this is the only state that cares about stall
					state <= !stall ? STATE_FINALIZE : STATE_MEMORY;
				end
				
				STATE_FINALIZE: begin
					state <= STATE_FETCH;
				end

				STATE_HALT: begin
					state <= STATE_HALT;
				end
			endcase
		end
	end
endmodule

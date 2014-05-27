module cpu_control(
	input wire reset,
	input wire clk,
	input wire en,
	input wire stall,
	input wire isIllegal,
	input wire isUnaligned,
	input wire isBadAccess,
	output reg [7:0] exceptionVector,
	output reg [STATE_INDEX_WIDTH-1:0] state
	);

	`include "cpu_defs.v"
	
	always @ (posedge clk) begin
		if (reset) begin
			state <= STATE_RESET;
			exceptionVector <= 8'h00;
		end else if (en) begin
			case (state)
				STATE_RESET: begin
					state <= STATE_FETCH;
					exceptionVector <= 8'h00;
				end

				STATE_FETCH: begin
					state <= stall ? state : STATE_DECODE;
				end

				STATE_DECODE: begin
					state <= STATE_ALU;
				end

				STATE_ALU: begin
					if (isIllegal) begin
						exceptionVector <= EXCEPTION_ILLEGAL;
						state <= STATE_EXCEPTION;
					end else state <= STATE_MEMORY;
				end

				STATE_MEMORY: begin
					state <= stall ? state : STATE_FINALIZE;
				end

				STATE_FINALIZE: begin
					state <= STATE_FETCH;
				end

				STATE_HALT: begin
					state <= STATE_HALT;
				end

				STATE_EXCEPTION: begin
					if (isIllegal) exceptionVector <= EXCEPTION_ILLEGAL;
					else if (isUnaligned) exceptionVector <= EXCEPTION_UNALIGNED;
					else if (isBadAccess) exceptionVector <= EXCEPTION_BAD_ACCESS;
					state <= STATE_FETCH;
				end
			endcase
		end
	end
endmodule

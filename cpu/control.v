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
					exceptionVector <= 8'd0;
				end

				STATE_FETCH: begin
					state <= stall ? state : STATE_DECODE;
				end

				STATE_DECODE: begin
					// TODO: Find a cleaner place to catch exception
					if (isUnaligned || isBadAccess) begin
						exceptionVector <= isUnaligned ? EXCEPTION_UNALIGNED 
							: EXCEPTION_BAD_ACCESS;
						state <= STATE_EXCEPTION;
					end else begin
						state <= stall ? state : STATE_ALU;
					end
				end

				STATE_ALU: begin
					// Note: we can never stall here because STATE_DECODE can't stall.
					// TODO: Find a cleaner place to catch exception
					if (isIllegal) begin
						exceptionVector <= EXCEPTION_ILLEGAL;
						state <= STATE_EXCEPTION;
					end else begin
						state <= STATE_MEMORY;
					end
				end

				STATE_MEMORY: begin
					state <= stall ? state : STATE_FINALIZE;
				end

				STATE_FINALIZE: begin
					state <= stall ? state : STATE_FETCH;
				end

				STATE_HALT: begin
					state <= stall ? state : STATE_HALT;
				end

				STATE_EXCEPTION: begin
					exceptionVector <= 8'd0; // instruction decoded before we get here
					state <= STATE_FETCH;
				end
			endcase
		end
	end
endmodule

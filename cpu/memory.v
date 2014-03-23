
//
//	
//			PUSH: begin
//				REGS[PC] <= REGS[PC] + 32'd1;
//				REGS[SP] <= REGS[SP] - 32'd4; // stack grows downward
//				state <= FETCH;
//			end
//			POP: begin
//				REGS[PC] <= REGS[PC] + 32'd1;
//				REGS[SP] <= REGS[SP] + 32'd4;
//				state <= FETCH;
//			end
module cpu_fetch(
	input wire clk, 
	input wire en, 
	input wire [REG_WIDTH-1:0] pc, 
	output reg[INSTR_WIDTH-1:0] instr);
	
	`include "defines.v"

	// TODO: fetch from real memory
	always @ (posedge clk) begin
		if (en) begin
			case (pc)
				'h00 : instr <= {MOVIU, R0, 24'h00_0000}; // address
				'h01 : instr <= {ADDI, R1, 24'sh1};
				'h02 : instr <= {ADDI, R2, 24'h00_4000};
				'h03 : instr <= {MOVIU, R3, 24'h00_1234};
				'h04 : instr <= {ADDIU, R3, 24'h00_5678};
				'h05 : instr <= {ADD, R0, R1, 21'h1};
				'h06 : instr <= {CMP, R0, R2, 21'h0};
				'h07 : instr <= {JL, -27'd2};
			
//				'h00 : instr <= {MOVIU, R0, 24'h00_0000}; // address
//				'h01 : instr <= {MOVIU, R1, 24'h00_0000}; // data
//				'h02 : instr <= {MOVIU, R3, 24'h00_0100}; // count = 0x01000000 (16MB)
//				'h03 : instr <= {MOVIU, SP, 24'h00_0000};
//				'h04 : instr <= {ADDI, SP, 24'h80}; // Stack starts at 0x80
//				'h05 : instr <= {STORE, (R0), R1, SIZE_16, 18'h0};
//				'h06 : instr <= {LOAD,  R2, (R0), SIZE_16, 18'h0};
//				'h07 : instr <= {CMP, R2, R1, 21'd0};
//				'h08 : instr <= {AND, R0, R0, 21'd0};// {JNE, 27'hc0baad - 27'h09}; // pc < "c0baad" 
//				'h09 : instr <= {ADDI, R0, 24'sh2}; // +2 for 16-bit word address
//				'h0a : instr <= {ADDI, R1, 24'sh2};
//				'h0b : instr <= {CMP, R0, R3, 21'd0};
//				'h0c : instr <= {JL, -27'd7};
//				'h0d : instr <= {MOVIU, R3, 8'h00, 16'h5678};
//				'h0e : instr <= {ADDI, R3, 24'h1234};
//				'h0f : instr <= {PUSH, R3, 24'd0};
//				'h10 : instr <= {POP, R4, 24'd0};
//				'h11 : instr <= {STORE, (R5), R3, SIZE_32, 18'h0};
//				'h12 : instr <= {LOAD, R6, (R5), SIZE_32, 18'h0};
				
		//		'h13 : instr <= {MOVIU, R0, 24'h0};
		//		'h14 : instr <= {MOV, R1, R0, 21'h0};
		//		'h15 : instr <= {ADDIU, R0, 24'h123456};
		//		'h16 : instr <= {ADDIU, R1, 24'h876543};
		//		'h17 : instr <= {MULT, R0, R1, 21'd0};
				default : instr <= {HLT, 27'h0};
			endcase
		end else begin
			instr <= instr;
		end
	end
endmodule

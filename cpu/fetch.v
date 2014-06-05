module cpu_fetch(
	input wire reset,
	input wire clk, 
	input wire en, 
	input wire [REG_WIDTH-1:0] pc,
	input wire [EXCEPTION_VECTOR_WIDTH-1:0] exceptionVector,
	output reg[INSTR_WIDTH-1:0] instr,
	output reg isUnaligned,
	output reg isBadAccess);

`include "cpu_defs.v"
parameter DEBUG = 1;
parameter MEM_SIZE = 1024;

//reg [INSTR_WIDTH-1:0] iram [MEM_SIZE] /* synthesis ram_init_file = "asm.mif" */;

	wire [31:0] iram [MEM_SIZE];
	genvar i;
	generate
		for (i = 0; i < MEM_SIZE; i = i + 1) begin:dummy
			case (i)
				// Verify PC is stable:
				// 'h00 : assign iram[i] = {ADDI, R0, 24'h01};

				// Vector table
				'h00 : assign iram[i] = {JMP, (27'h00_0100) >> 2};
				'h01 : assign iram[i] = {JMP, {27'h00_0300} >> 2};
				'h02 : assign iram[i] = {JMP, {27'h00_0310} >> 2};
				'h03 : assign iram[i] = {JMP, {27'h00_0320} >> 2};

				// Reset starts at 0x100 (0x40 word address)
				'h40 : assign iram[i] = {MOVIU, R0, 24'h00_0000}; // address
				'h41 : assign iram[i] = {MOVIU, R1, 24'h00_0000}; // data
				'h42 : assign iram[i] = {MOVIU, R3, 24'h00_0100}; // count = 0x01000000 (16MB)
				'h43 : assign iram[i] = {SHIFT, R3, 24'h00_0001};
				'h44 : assign iram[i] = {ADDI, SP, 24'h80}; // Stack starts at 0x80
				//'h45 : assign iram[i] = {MOV, R2, R1, 21'd0};
				//'h46 : assign iram[i] = {MOV, R2, R1, 21'd0};
				'h45 : assign iram[i] = {STORE, (R0), R1, SIZE_32, 18'h0};
				'h46 : assign iram[i] = {LOAD,  R2, (R0), SIZE_32, 18'h0};
				'h47 : assign iram[i] = {CMP, R2, R1, 21'd0};
				'h48 : assign iram[i] = {JNE, 27'hb0 - i[26:0]}; // bad compare
				'h49 : assign iram[i] = {ADDI, R0, 24'sh4}; // +4 for 16-bit word address
				'h4a : assign iram[i] = {ADDI, R1, 24'sh4};
				'h4b : assign iram[i] = {CMPIU, R0, 24'h800000};
				'h4c : assign iram[i] = {JL, 27'h45 - i[26:0]};
				'h4d : assign iram[i] = {MOVIU, R3, 24'h00_1234};
				'h4e : assign iram[i] = {ADDI, R3, 24'h00_5678};
				'h4f : assign iram[i] = {PUSH, R3, 24'd0}; // R3 = 0x12345678
				'h50 : assign iram[i] = {POP, R4, 24'd0}; // R4 <= 0x12345678
				//'h51 : assign iram[i] = {JMP, {27'h80_0000} >> 2};
				//'h53 : assign iram[i] = {MULT, R0, R3, 21'd0};

				// Write Text Memory
				'h52 : assign iram[i] = {MOVIU, R0, 24'h00_8001}; // h80010000
				'h53 : assign iram[i] = {MOVIU, R2, 24'h00_8002}; // h80020000
				'h54 : assign iram[i] = {MOVIU, R1, 24'h00_0000};
				'h55 : assign iram[i] = {ADDI,  R1, 24'h00_0061}; // 'a'
				'h56 : assign iram[i] = {STORE, (R0), R1, 21'd0};
				'h57 : assign iram[i] = {ADDI, R0, 24'd4};
				'h58 : assign iram[i] = {ADDI, R1, 24'd1};
				'h59 : assign iram[i] = {CMP, R0, R2, 21'd0};
				'h5a : assign iram[i] = {JL, 27'h56 - i[26:0]};

				// Check push/pop 0x180
				'h60 : assign iram[i] = {MOVIU, SP, 24'h00_0000};
				'h61 : assign iram[i] = {ADDI, SP, 24'h00_0080}; // Stack starts at 0x80
				'h62 : assign iram[i] = {MOVIU, R0, 24'h00_1234};
				'h63 : assign iram[i] = {ADDI, R0, 24'h00_5678};
				'h64 : assign iram[i] = {PUSH, R0, 24'd0};
				'h65 : assign iram[i] = {MOV, R4, SP, 21'd0}; // preserve SP's contents so we can look
				'h66 : assign iram[i] = {POP, R1, 24'd0};

				// Bad compare 0x2c0
				'hb0 : assign iram[i] = {HLT, 27'd0};

				// Illegal instruction 0x300
				'hc0 : assign iram[i] = {MOVIU, R0, 24'h00_177e};
				'hc1 : assign iram[i] = {ADDI, R0, 24'h00_6a70};

				// Unaligned access 0x310
				'hc4 : assign iram[i] = {MOVIU, R0, 24'h00_acce};
				'hc5 : assign iram[i] = {ADDI, R0, 24'h55ed};

				// Bad access 0x320
				'hc8 : assign iram[i] = {MOVIU, R0, 24'h00_bada};
				'hc9 : assign iram[i] = {ADDI, R0, 24'hcce5};

				default: assign iram[i] = {HLT, 27'd0};
			endcase
		end
	endgenerate

	always @ (posedge clk) begin
		if (reset) begin
			isUnaligned <= 1'b0;
			isBadAccess <= 1'b0;
		end else if (en) begin
			if (pc[1:0] != 2'b00) begin
				isUnaligned <= 1'b1;
			end else if (pc >= MEM_SIZE) begin
				isBadAccess <= 1'b1;
			end else begin
				isUnaligned <= 1'b0; // clear cause registers
				isBadAccess <= 1'b0;
				instr <= iram[pc[11:2]];
			end
		end else begin
			instr <= instr;
		end
	end
endmodule

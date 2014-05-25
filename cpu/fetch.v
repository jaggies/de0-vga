module cpu_fetch(
	input wire clk, 
	input wire en, 
	input wire [REG_WIDTH-1:0] pc, 
	output reg[INSTR_WIDTH-1:0] instr,
	output wire stall);

	`include "cpu_defs.v"

	reg [19:0] counter;
	wire [31:0] iram [0:1023];

	assign stall = 0 && counter != 0;

	always @ (posedge clk) begin
		counter <= counter + 20'b1;
	end

	genvar i;
	generate
		for (i = 0; i < 1024; i = i + 1) begin:dummy
			case (i)
				// Verify PC is stable:
				// 'h00 : assign iram[i] = {ADDI, R0, 24'h01};

				// Memory test
				'h00 : assign iram[i] = {MOVIU, R0, 24'h00_0000}; // address
				'h01 : assign iram[i] = {MOVIU, R1, 24'h00_0000}; // data
				'h02 : assign iram[i] = {MOVIU, R3, 24'h00_0100}; // count = 0x01000000 (16MB)
				'h03 : assign iram[i] = {SHIFT, R3, 24'h00_0001};
				'h04 : assign iram[i] = {ADDI, SP, 24'h80}; // Stack starts at 0x80
				'h05 : assign iram[i] = {STORE, (R0), R1, SIZE_16, 18'h0};
				'h06 : assign iram[i] = {LOAD,  R2, (R0), SIZE_16, 18'h0};
				'h07 : assign iram[i] = {CMP, R2, R1, 21'd0};
				'h08 : assign iram[i] = {AND, R0, R0, 21'd0};// {JNE, 27'hc0baad - 27'h09}; // pc < "c0baad" 
				'h09 : assign iram[i] = {ADDI, R0, 24'sh2}; // +2 for 16-bit word address
				'h0a : assign iram[i] = {ADDI, R1, 24'sh2};
				'h0b : assign iram[i] = {CMPIU, R0, 24'h800000};
				'h0c : assign iram[i] = {JL, -27'd7};
				'h0d : assign iram[i] = {MOVIU, R3, 8'h00, 16'h1234};
				'h0e : assign iram[i] = {ADDI, R3, 24'h5678};
				'h0f : assign iram[i] = {PUSH, R3, 24'd0};
				'h10 : assign iram[i] = {POP, R4, 24'd0};
				'h11 : assign iram[i] = {STORE, (R5), R3, SIZE_32, 18'h0};
				'h12 : assign iram[i] = {LOAD, R6, (R5), SIZE_32, 18'h0};
				'h13 : assign iram[i] = {MULT, R0, R3, 21'd0};
				default: assign iram[i] = {HLT, 27'd0};
			endcase
		end
	endgenerate

	always @ (posedge clk) begin
		if (en) begin
			if (pc < 1024) instr <= iram[pc[9:0]];
			else instr <= {HLT, 27'd0};
		end else begin
			instr <= instr;
		end
	end
endmodule

module simpleCpu(
	// Basic CPU signals
	input wire reset,
	input wire cpu_clk,
	input [DATA_WIDTH-1:0] cpu_data_in,
	output reg [DATA_WIDTH-1:0] cpu_data_out,
	output reg [ADDR_WIDTH-1:0] cpu_addr,
	output reg cpu_read,
	output reg cpu_write,
	
	// For debugging purposes. TODO: Remove these someday...
	output [REG_WIDTH-1:0] _pc,
	output [REG_WIDTH-1:0] _r0,
	output [REG_WIDTH-1:0] _r1,
	output [REG_WIDTH-1:0] _r2,
	output [REG_WIDTH-1:0] _r3,
	output [REG_WIDTH-1:0] _state,
	output [7:0] status
);

parameter DATA_WIDTH = 16;
parameter ADDR_WIDTH = 24;
parameter REG_WIDTH = 32;
localparam INSTR_WIDTH = 32;
localparam [(REG_WIDTH - DATA_WIDTH)-1:0] REG_PAD = 0;

// Register pseudonyms
localparam R0 = 4'd0;
localparam R1 = 4'd1;
localparam R2 = 4'd2;
localparam R3 = 4'd3;
localparam R4 = 4'd4;
localparam R5 = 4'd5;
localparam R6 = 4'd6;
localparam R7 = 4'd7;

// Format16: [op][dst][src][data16]
// Format24: [op][dst][data24]
wire [3:0] opCode = instr[31:28];
wire [3:0] dstReg = instr[27:24];
wire [3:0] srcReg = instr[23:20];
wire [23:0] data24 = instr[23:0]; // MOVIU
wire signed [23:0] sdata24 = instr[23:0]; // MOVIS

// Registers
reg [REG_WIDTH-1:0] pc;
reg [REG_WIDTH-1:0] REGS [3:0];
reg [INSTR_WIDTH-1:0] instr; // current instruction

// Debugging
assign _pc = pc;
assign _r0 = REGS[0];
assign _r1 = REGS[1];
assign _r2 = REGS[2];
assign _r3 = REGS[3];
assign _state = state;

// Instructions
localparam NOP    = 4'h0;
localparam MOVIU	= 4'h1; // MOVIU Rx, data24 : Rx <= [0]data24
localparam MOVIS	= 4'h2; // MOVIS Rx, sdata24 : Rx <= [sign]data24
localparam STORL	= 4'h3; // STORL (Rx), Ry : (Rx) <= Ry[15:0]
localparam LOADL  = 4'h4; // LOADL Ry, (Rx) : Ry[15:0] <= (Rx)
localparam ADDIU	= 4'h5; // ADDI Rx, data24 : Rx <= Rx + data24
localparam CMPI	= 4'h6; // CMPI Rx, data24 : eq <= Rx[23:0] == data24, lt <= ...
localparam JLI		= 4'h7; // JLI sdata24 : pc <= lt ? pc + sdata24
localparam HLT 	= 4'h8; // HALT

// States
localparam FETCH = 0;
localparam DECODE = 1;
localparam READ = 2;
localparam WRITE = 3;
localparam HALT = 4; 
reg [3:0] state = FETCH;
reg lt, gt, eq;

assign status = {5'b0, lt, gt, eq};

always @ (posedge cpu_clk) begin
	case (state) 
		FETCH: begin
			// TODO: fetch from real memory (instr <= mem[pc])
			cpu_read = 1'b0;
			cpu_write = 1'b0;
			case (pc)
				0 : instr <= {MOVIU, R0, 24'h800000}; // address
				1 : instr <= {MOVIU, R1, 24'h0}; // data
				2 : instr <= {STORL,(R0), R1, 20'h0};
				3 : instr <= {ADDIU, R0, 24'sh1};
				4 : instr <= {ADDIU, R1, 24'sh1};
				5 : instr <= {CMPI, R1, 24'd256};
				6 : instr <= {JLI, 4'b0, -24'd4};
				7 : instr <= {NOP, 28'd0};
				8 : instr <= {HLT, 28'd0};
				default : instr <= {HLT, 28'd0};
			endcase
			state <= DECODE;
		end
		DECODE: begin
			case (opCode)
				MOVIU: begin 
					REGS[dstReg] <= data24;
					pc <= pc + 32'd1;
					state <= FETCH;
				end
				MOVIS: begin
					REGS[dstReg] <= sdata24;
					pc <= pc + 32'd1;
					state <= FETCH;
				end
				STORL: begin
					cpu_addr <= REGS[dstReg][ADDR_WIDTH-1:0];
					cpu_data_out <= REGS[srcReg][DATA_WIDTH-1:0];
					cpu_write <= 1'b1; 
					pc <= pc + 32'd1;
					state <= WRITE;
				end
				LOADL: begin
					cpu_addr <= REGS[dstReg][ADDR_WIDTH-1:0];
					cpu_read <= 1'b1;
					state = READ;
					pc <= pc + 32'd1;
				end
				ADDIU: begin
					REGS[dstReg] <= REGS[dstReg] + data24;
					pc <= pc + 32'd1;
					state = FETCH;
				end
				CMPI: begin
					lt <= REGS[dstReg][23:0] < data24;
					eq <= REGS[dstReg][23:0] == data24;
					gt <= REGS[dstReg][23:0] > data24;
					pc <= pc + 32'd1;
					state <= FETCH;
				end
				JLI: begin
					pc <= pc + (lt ? {{8{sdata24[23]}}, sdata24[23:0]} : (32'd1));
					state <= FETCH;
				end
				NOP: begin
					pc <= pc + 32'd1;
					state <= FETCH;
				end
				default: begin
					state <= HALT;
				end
			endcase
		end
		READ: begin // TODO: handle signed read
			REGS[dstReg] <= {REG_PAD, cpu_data_in};
			cpu_write <= 1'd0;
			cpu_read <= 1'd0;
			state <= FETCH;
		end
		WRITE: begin
			cpu_write <= 1'd0;
			cpu_read <= 1'd0;
			state <= FETCH;
		end
		HALT: begin
			pc <= pc;
		end
	endcase
end
endmodule


	

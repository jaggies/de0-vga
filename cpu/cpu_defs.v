// General CPU parameters
parameter DATA_BUS_WIDTH = 32;
parameter ADDR_BUS_WIDTH = 32;
parameter REG_WIDTH = 32;
parameter OPCODE_WIDTH = 5;
parameter OPARG_WIDTH = 3; // shared with srcReg - used by SHIFT
parameter REG_INDEX_WIDTH = 3;
parameter OP_SRC_WIDTH = REG_INDEX_WIDTH;
parameter OP_DST_WIDTH = REG_INDEX_WIDTH;
parameter OP_SIZE_WIDTH = REG_INDEX_WIDTH;
parameter GP_NREGS = (1 << REG_INDEX_WIDTH);
parameter INSTR_WIDTH = 32; // OPCODE_WIDTH + OP_SRC_WIDTH + OP_DST_WIDTH + OP_SIZE_WIDTH + 18;

// opSize - for load/store  TODO: reduce to 2 bits
parameter SIZE_8  = 3'b000;
parameter SIZE_16 = 3'b001;
parameter SIZE_32 = 3'b010;

// Register pseudonyms
parameter R0 = 3'd0;
parameter R1 = 3'd1;
parameter R2 = 3'd2;
parameter R3 = 3'd3;
parameter R4 = 3'd4;
parameter R5 = 3'd5;
parameter R6 = 3'd6;
parameter R7 = 3'd7;
parameter FP = R5;
parameter SP = R6;
parameter PC = R7;

// Shift field
parameter SHIFT_RIGHT_LOGICAL = 0;
parameter SHIFT_RIGHT_ARITHMETIC = 1;
parameter SHIFT_LEFT_LOGICAL = 2;
parameter SHIFT_LEFT_ARITHMETIC = 3;

// Pipeline states
parameter STATE_INDEX_WIDTH = 3;

parameter STATE_RESET = 3'd0;
parameter STATE_FETCH = 3'd1;
parameter STATE_DECODE = 3'd2;
parameter STATE_ALU = 3'd3;
parameter STATE_MEMORY = 3'd4;
parameter STATE_FINALIZE = 3'd5;
parameter STATE_HALT = 3'd6;
parameter STATE_EXCEPTION = 3'd7;

// Reg-Reg operations
parameter AND		= 5'h00; // AND Rx, Ry : Rx <= Rx & Ry
parameter OR		= 5'h01; // OR Rx, Ry : Rx <= Rx | Ry
parameter XOR		= 5'h02; // XOR Rx, Ry : Rx <= Rx ^ Ry
parameter NOT		= 5'h03; // NOT Rx, Ry : Rx <= ~Ry
parameter ADD		= 5'h04; // ADD Rx, Ry : Rx <= Rx + Ry
parameter ADC		= 5'h05; // ADD Rx, Ry : Rx <= Rx + Ry + carry
parameter SUB		= 5'h06; // SUB Rx, Ry : Rx <= Rx - Ry
parameter MULT 	= 5'h07; // MULT Rx,Ry : Rx:Ry <= Rx * Ry
parameter DIV		= 5'h08; // DIV Rx,Ry : Rx <= Rx / Ry, Ry <= Rx % Ry

parameter CMP		= 5'h09; // CMP Rx, Ry : {eq,lt,gt} <= Rx cmp Ry
parameter XCHG		= 5'h0a; // XCHG Rx, Ry : tmp <= Rx; Rx <= Ry; Ry <= tmp
parameter MOV		= 5'h0b; // MOV Rx, Ry : Ry <= Rx

// Memory operations
parameter LOAD 	= 5'h0c; // LOAD.sz (Rx + data24s), Ry : (Rx)[sz] <= Ry[sz]
parameter STORE	= 5'h0d; // STORE.sz Ry, (Rx + data24s) : Ry[15:0] <= (Rx)
parameter PUSH		= 5'h0e; // PUSH Rx : (sp) <= Rx, sp <= sp - 4
parameter POP		= 5'h0f; // POP Rx : Rx < (sp), sp <= sp + 4

// Immediate operations
parameter MOVIU	= 5'h10; // MOVIU Rx, #data16 : Rx <= {data16, 16'b0}
parameter ADDI		= 5'h11; // ADDI Rx, #data24 : Rx <= Rx + SIGNED(data24)
parameter ADDIU   = 5'h12; // ADDIU Rx, #data24 : Rx <= Rx + UNSIGNED(data24)
parameter CMPIU	= 5'h13; // CMPIU Rx, #data24 : eq <= Rx[23:0] == UNSIGNED(data24), lt <= ...
parameter SHIFT	= 5'h14; // SHIFT Rx, #data6s: Rx <= data6s[5] ? Rx << data6 : Rx >> data6[4:0]

// Branch
parameter JL		= 5'h15; // JL data27 : pc <= lt ? pc + (SIGNED(sdata27) << 4) : pc + 4
parameter JNE		= 5'h16; // JNE data27 : pc <= eq ? (pc + 4) : (pc + (SIGNED(sdata27) << 4))
parameter JR		= 5'h17; // JR Rx, data24 : pc <= Rx + data24
parameter JSR		= 5'h18; // JSR Rx, data24 : Rx <= pc, pc <= pc + SIGNED(data24)
parameter RSR		= 5'h19; // RSR Rx : pc <= Rx
parameter JMP		= 5'h1a; // JMP data27s
parameter HLT		= 5'h1f; // HALT

// Exception vectors
parameter EXCEPTION_VECTOR_WIDTH = 8;
parameter EXCEPTION_ILLEGAL = 8'h04; // illegal instruction
parameter EXCEPTION_UNALIGNED = 8'h08; // accessing memory that's not aligned to 32-bits
parameter EXCEPTION_BAD_ACCESS = 8'h0c; // accessing memory that doesn't exist

`define SIGNED16(d) {{16{d[15]}}, d[15:0]}
`define SIGNED18(d) {{14{d[17]}}, d[17:0]}
`define SIGNED24(d) {{8{d[23]}}, d[23:0]}
`define SIGNED27(d) {{5{d[26]}}, d[26:0]}
`define UNSIGNED24(d) {{8{1'b0}}, d[23:0]}

// Used for PC address calculation (always points to a word)
`define PCSIGNED24(d) {{6{d[23]}}, d[23:0], 2'b00}
`define PCSIGNED27(d) {{3{d[26]}}, d[26:0], 2'b00}

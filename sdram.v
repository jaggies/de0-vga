// SDRAM controller based on IS42S16160B data sheet
module sdram (
    // SDRAM interface
    input sd_clk,
    inout [15:0] sd_data,
    output reg [12:0] sd_addr,
    output reg [1:0] sd_dqm,
    output reg [1:0] sd_ba,
    output sd_cs,
    output sd_we,
    output sd_ras,
    output sd_cas,

    // CPU interface
    input cpu_init,
    input cpu_clk,
    input [15:0] cpu_din,
    output reg [63:0] cpu_dout,
    input [23:0] cpu_addr,
    input [1:0] cpu_ds, // odd/even data strobe
    input cpu_oe,
    input cpu_we
);

// TODO: Make these configurable
localparam RAS_CAS_DELAY = 3'd3;  // RAS -> CAS delay in sd_clk cycles
localparam INITIAL_DELAY = 5'h1f;  // sd_clk cycles to initialize SDRAM (min 200us)

// SDRAM commands (IS42S16160B, p.8)
localparam SDRAM_CMD_LOAD_MODE = 4'b0000;
localparam SDRAM_CMD_AUTO_REFRESH = 4'b0001;
localparam SDRAM_CMD_PRECHARGE = 4'b0010;
localparam SDRAM_CMD_ACTIVE = 4'b0011;
localparam SDRAM_CMD_WRITE = 4'b0100;
localparam SDRAM_CMD_READ = 4'b0101;
localparam SDRAM_CMD_TERM_BURST = 4'b0110;
localparam SDRAM_CMD_NOP = 4'b0111;
localparam SDRAM_CMD_INH = 4'b1111;

// Mode register definition (IS42S16160B, p.24) (TODO: Make configurable?)
localparam BURST_MODE_WRITE = 1'b1; // Write burst (0) Programmable, (1) Single location
localparam LATENCY_MODE = 3'd3; // CAS latency (sd_clk cycles)
localparam BURST_TYPE = 1'b0;   // (0) Sequential, (1) Interleaved
localparam BURST_LENGTH = 3'b010; // 000=1, 001=2, 010=4, 011=8, 111=full page
localparam MODE = {
	3'b000, BURST_MODE_WRITE, 2'b00, LATENCY_MODE, BURST_TYPE, BURST_LENGTH
};

localparam STATE_FIRST     = 4'd0;
localparam STATE_CMD_START = 4'd1;
localparam STATE_CMD_CONT  = STATE_CMD_START + RAS_CAS_DELAY;
localparam STATE_READ      = STATE_CMD_CONT + LATENCY_MODE + 4'd1;
localparam STATE_LAST      = 4'd15;

// Storage
reg [3:0] cmd;
reg [3:0] state;
reg [1:0] burst_addr;
reg [15:0] tmp_data;

assign sd_cs  = cmd[3];
assign sd_ras = cmd[2];
assign sd_cas = cmd[1];
assign sd_we  = cmd[0];
assign sd_data = cpu_we ? cpu_din : 16'bZZZZZZZZZZZZZZZZ; // high impedance

// Delays SDRAM until INITIAL_DELAY cycles after FPGA initializes
reg [4:0] reset_counter;
always @(posedge sd_clk) begin
    if (cpu_init) reset_counter <= INITIAL_DELAY;
    else if ((state == STATE_LAST) && (reset_counter != 0))
        reset_counter <= reset_counter - 5'd1;
end

// Synchronize state to cpu_clk
always @(posedge sd_clk) begin
	if (((state == STATE_LAST) && (cpu_clk == 0))
			|| ((state == STATE_FIRST) && (cpu_clk == 1))
			|| ((state != STATE_LAST) && (state != STATE_FIRST))) begin
       state <= state + 4'd1;
	end
end

always @(posedge sd_clk) begin
    cmd <= SDRAM_CMD_INH;
    // Initialization cycles
    if (reset_counter != 0) begin
        if (state == STATE_CMD_START) begin
            if (reset_counter == 13) begin
                cmd <= SDRAM_CMD_PRECHARGE;
                sd_addr[10] <= 1'b1; // precharge all banks
            end
            if (reset_counter == 2) begin
                cmd <= SDRAM_CMD_LOAD_MODE;
                sd_addr <= MODE; // TODO: ensure ba[1:0] == 0
            end
        end
    end
    // Running
    else begin
        if (cpu_we || cpu_oe) begin
            // RAS
            if (state == STATE_CMD_START) begin
                cmd <= SDRAM_CMD_ACTIVE;
                sd_addr <= { 1'b0, cpu_addr[19:8] };
                sd_ba <= cpu_addr[21:20];
                if (!cpu_we) sd_dqm <= 2'b00; // TODO: exports both bytes?
                else sd_dqm <= ~cpu_ds;
                burst_addr <= cpu_addr[1:0]; // TODO: width varies by burst len
            end

            // CAS
            if (state == STATE_CMD_CONT) begin
                cmd <= cpu_we ? SDRAM_CMD_WRITE : SDRAM_CMD_READ;
                sd_addr <= { 4'b0010, cpu_addr[22], cpu_addr[7:0] };  // auto precharge
            end

            // Read
            if (cpu_oe) begin
                // TODO: Should be able to just assign cpu_dout[x] to sd_data.
                if ((state >= STATE_READ) && (state < STATE_READ + 4'd4))
                    tmp_data <= sd_data;
                if ((state >= STATE_READ + 4'd1) && (state < STATE_READ+4'd5)) begin
                    case (burst_addr)
                        2'd0: cpu_dout[15:0] <= tmp_data;
                        2'd1: cpu_dout[31:16] <= tmp_data;
                        2'd2: cpu_dout[47:32] <= tmp_data;
                        2'd3: cpu_dout[63:48] <= tmp_data;
                    endcase
                    burst_addr <= burst_addr + 2'd1;
                end
            end
        end
        // idle
        else begin
            if (state == STATE_CMD_START)
                cmd <= SDRAM_CMD_AUTO_REFRESH;
        end
    end
end
endmodule

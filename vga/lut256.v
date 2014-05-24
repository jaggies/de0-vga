// A 256-entry LUT for 8-bit per pixel graphics modes
module lut256(input clk, input reset, input [23:0] data, 
			input [7:0] addr, input cs, input we, output [23:0] q);
    reg [23:0] ram[255:0];
    reg [7:0] addr_reg;
    
    always @ (posedge clk)
    begin
        if (we && cs) ram[addr] <= data;
        addr_reg <= addr;
        // hack value into register
        // ram[addr_reg] <= {addr_reg[7:0],addr_reg[7:0],addr_reg[7:0]};
        // addr_reg <= addr_reg + 8'b1;
    end
    // Continuously output ram data
    assign q = ram[addr_reg];
endmodule

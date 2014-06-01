module hex2led(input [31:0] data,
    input  wire [7:0] en,
    output wire [6:0] hex7,
    output wire [6:0] hex6,
    output wire [6:0] hex5,
    output wire [6:0] hex4,
    output wire [6:0] hex3,
    output wire [6:0] hex2,
    output wire [6:0] hex1,
    output wire [6:0] hex0);

function [6:0] hex2segment(input wire en, input wire [3:0] hex);
	begin
		case({!en,hex})
			5'h0: hex2segment = 7'b1000000;
			5'h1: hex2segment = 7'b1111001;        // ---t----
			5'h2: hex2segment = 7'b0100100;        // |      |
			5'h3: hex2segment = 7'b0110000;        // lt    rt
			5'h4: hex2segment = 7'b0011001;        // |      |
			5'h5: hex2segment = 7'b0010010;        // ---m----
			5'h6: hex2segment = 7'b0000010;        // |      |
			5'h7: hex2segment = 7'b1111000;        // lb    rb
			5'h8: hex2segment = 7'b0000000;        // |      |
			5'h9: hex2segment = 7'b0010000;        // ---b----
			5'ha: hex2segment = 7'b0001000;
			5'hb: hex2segment = 7'b0000011;
			5'hc: hex2segment = 7'b1000110;
			5'hd: hex2segment = 7'b0100001;
			5'he: hex2segment = 7'b0000110;
			5'hf: hex2segment = 7'b0001110;
			default: hex2segment = 7'b1111111; // display off
		endcase
	end
endfunction

assign hex0 = hex2segment(en[0], data[3:0]);
assign hex1 = hex2segment(en[1], data[7:4]);
assign hex2 = hex2segment(en[2], data[11:8]);
assign hex3 = hex2segment(en[3], data[15:12]);
assign hex4 = hex2segment(en[4], data[19:16]);
assign hex5 = hex2segment(en[5], data[23:20]);
assign hex6 = hex2segment(en[6], data[27:24]);
assign hex7 = hex2segment(en[7], data[31:28]);

endmodule

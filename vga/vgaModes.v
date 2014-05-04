module vgaModes(mode, hpix, hstart, hend, htotal, vpix, vstart, vend, vtotal);
	input [2:0] mode;
	output reg [11:0] hpix, hstart, hend, htotal, vpix, vstart, vend, vtotal;

	always @(mode) begin
	case (mode)
	    3'd0: begin
		// 640x480@60Hz 25.2MHz  M=1 N=2
		hpix<=11'd640; hstart<=11'd656; hend<=11'd752; htotal<=11'd800;
		vpix<=11'd480; vstart<=11'd490; vend<=11'd492; vtotal<=11'd525;
	    end

	    3'd1: begin
		// 800x600@60Hz 40.0MHz
		hpix<=12'd800;  hstart<=12'd840;  hend<=12'd968;  htotal<=12'd1056;
		vpix<=12'd600;  vstart<=12'd601;  vend<=12'd605;  vtotal<=12'd628;
	    end
	
	    3'd2: begin
		// 1024x768@60Hz 65 MHz  M=13 N=10
		hpix<=11'd1024; hstart<=11'd1048; hend<=11'd1184; htotal<=11'd1344;
		vpix<=11'd768;  vstart<=11'd771;  vend<=11'd777;  vtotal<=11'd806;
	    end

	    3'd3: begin
		// 1280x1024@60Hz 108.333MHz M=13 N=6
		hpix<=12'd1280; hstart<=12'd1310; hend<=12'd1430; htotal<=12'd1650;
		vpix<=12'd1024; vstart<=12'd1027; vend<=12'd1030; vtotal<=12'd1065;
	    end

	    3'd4: begin
		// 1600x1024@60Hz 108.333MHz M=13 n=6
		hpix<=12'd1600; hstart<=12'd1620; hend<=12'd1655; htotal<=12'd1700;
		vpix<=12'd1024; vstart<=12'd1027; vend<=12'd1063; vtotal<=12'd1066;
	    end

		3'd5: begin
		// "1920x1080@60" 148.5MHz 1920 1960 2016 2200 1080 1082 1088 1125
		hpix<=12'd1920; hstart<=12'd1960; hend<=12'd2016; htotal<=12'd2200;
		vpix<=12'd1080; vstart<=12'd1082; vend<=12'd1088; vtotal<=12'd1126;
	    end

		3'd6: begin
		// "1920x1200@60" 154.0MHz 1920 1968 2000 2080 1200 1203 1209 1235
		hpix<=12'd1920; hstart<=12'd1968; hend<=12'd2000; htotal<=12'd2080;
		vpix<=12'd1200; vstart<=12'd1203; vend<=12'd1209; vtotal<=12'd1235;
		end

		3'd7: begin
		// "2560x1600@60" 268.0MHz
		hpix<=12'd2560; hstart<=12'd2608; hend<=12'd2640; htotal<=12'd2720;
		vpix<=12'd1600; vstart<=12'd1603; vend<=12'd1609; vtotal<=12'd1646;
		end

//		3'd7: begin
//		// Test
//		hpix<=12'd15; hstart<=12'd19; hend<=12'd23; htotal<=12'd27;
//		vpix<=12'd15; vstart<=12'd19; vend<=12'd23; vtotal<=12'd27;
//		end
	endcase
	end
endmodule
